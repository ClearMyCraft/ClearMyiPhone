import Contacts
import Foundation
import ClearMyiPhoneCore

/// Local Contacts bridge that guarantees a timestamped `.vcf` vCard backup snapshot in app Documents
/// BEFORE executing any `CNSaveRequest` merge or incomplete-contact cleanup.
public final class ContactsDeclutterService: @unchecked Sendable {
    public static let shared = ContactsDeclutterService()
    private let store = CNContactStore()
    public let backupVault = ContactsBackupVault()

    private init() {}

    public func authorizationStatus() -> CNAuthorizationStatus {
        CNContactStore.authorizationStatus(for: .contacts)
    }

    public func requestAccess() async -> Bool {
        (try? await store.requestAccess(for: .contacts)) ?? false
    }

    public func scanLocalContacts() throws -> ContactsDeclutterReport {
        let cnContacts = try fetchAllCNContacts()
        let records = cnContacts.map(Self.mapToRecord)
        return ContactsDeclutterEngine.analyze(contacts: records)
    }

    /// Creates a mandatory `.vcf` backup snapshot FIRST, then merges the specified duplicate clusters via `CNSaveRequest`.
    @discardableResult
    public func backupAndMerge(clusters: [ContactDuplicateCluster]) throws -> ContactsBackupItem {
        let allCNContacts = try fetchAllCNContacts()
        let vcardData = try CNContactVCardSerialization.data(with: allCNContacts)

        // MANDATORY SAFETY GUARANTEE: Persist & verify .vcf snapshot BEFORE any CNSaveRequest executes.
        let snapshot = try backupVault.saveSnapshot(
            vcardData: vcardData,
            contactCount: allCNContacts.count
        )

        let byID = Dictionary(uniqueKeysWithValues: allCNContacts.map { ($0.identifier, $0) })
        let saveRequest = CNSaveRequest()

        for cluster in clusters {
            let preview = cluster.mergedPreview
            guard let primary = byID[preview.primaryContactID],
                  let mutablePrimary = primary.mutableCopy() as? CNMutableContact
            else {
                continue
            }
            let redundant = preview.redundantContactIDs.compactMap { byID[$0] }

            if mutablePrimary.givenName.isEmpty { mutablePrimary.givenName = preview.givenName }
            if mutablePrimary.familyName.isEmpty { mutablePrimary.familyName = preview.familyName }
            if mutablePrimary.organizationName.isEmpty { mutablePrimary.organizationName = preview.organizationName }
            Self.carryOverDetails(from: redundant, to: mutablePrimary)
            saveRequest.update(mutablePrimary)

            for contact in redundant {
                if let mutableDup = contact.mutableCopy() as? CNMutableContact {
                    saveRequest.delete(mutableDup)
                }
            }
        }

        try store.execute(saveRequest)
        return snapshot
    }

    /// Creates a mandatory `.vcf` backup snapshot FIRST, then deletes selected incomplete shell contacts.
    @discardableResult
    public func backupAndDeleteIncomplete(contactIDs: [String]) throws -> ContactsBackupItem {
        let allCNContacts = try fetchAllCNContacts()
        let vcardData = try CNContactVCardSerialization.data(with: allCNContacts)
        let snapshot = try backupVault.saveSnapshot(
            vcardData: vcardData,
            contactCount: allCNContacts.count
        )

        let byID = Dictionary(uniqueKeysWithValues: allCNContacts.map { ($0.identifier, $0) })
        let saveRequest = CNSaveRequest()
        for id in contactIDs {
            if let target = byID[id], let mutable = target.mutableCopy() as? CNMutableContact {
                saveRequest.delete(mutable)
            }
        }
        try store.execute(saveRequest)
        return snapshot
    }

    /// Adds back the contacts from a saved `.vcf` snapshot that are no longer in the address book.
    /// Contacts that still exist unchanged are skipped, so restoring never creates a second copy of everyone.
    public func restoreContacts(from backup: ContactsBackupItem) throws -> Int {
        let data = try Data(contentsOf: backup.fileURL)
        let parsed = try CNContactVCardSerialization.contacts(with: data)
        guard !parsed.isEmpty else { return 0 }

        let existing = try fetchAllCNContacts().map(Self.mapToRecord)
        let missing = ContactsDeclutterEngine.indicesMissing(
            from: existing,
            backup: parsed.map(Self.mapToRecord)
        )
        guard !missing.isEmpty else { return 0 }

        let saveRequest = CNSaveRequest()
        for index in missing {
            if let mutable = parsed[index].mutableCopy() as? CNMutableContact {
                saveRequest.add(mutable, toContainerWithIdentifier: nil)
            }
        }
        try store.execute(saveRequest)
        return missing.count
    }

    /// Copies everything the kept card lacks from the cards about to be deleted, keeping the original labels.
    /// Notes are the one exception: Apple only lets approved apps read them.
    private static func carryOverDetails(from sources: [CNContact], to target: CNMutableContact) {
        var phoneKeys = Set(target.phoneNumbers.map { ContactsDeclutterEngine.phoneMergeKey($0.value.stringValue) })
        var emailKeys = Set(target.emailAddresses.map { ContactsDeclutterEngine.normalizeEmail($0.value as String) })

        for source in sources {
            for phone in source.phoneNumbers
            where phoneKeys.insert(ContactsDeclutterEngine.phoneMergeKey(phone.value.stringValue)).inserted {
                target.phoneNumbers.append(CNLabeledValue(label: phone.label, value: phone.value))
            }
            for email in source.emailAddresses
            where emailKeys.insert(ContactsDeclutterEngine.normalizeEmail(email.value as String)).inserted {
                target.emailAddresses.append(CNLabeledValue(label: email.label, value: email.value))
            }
            for address in source.postalAddresses
            where !target.postalAddresses.contains(where: { $0.value.isEqual(address.value) }) {
                target.postalAddresses.append(CNLabeledValue(label: address.label, value: address.value))
            }
            for page in source.urlAddresses
            where !target.urlAddresses.contains(where: { $0.value.isEqual(page.value) }) {
                target.urlAddresses.append(CNLabeledValue(label: page.label, value: page.value))
            }
            for profile in source.socialProfiles
            where !target.socialProfiles.contains(where: { $0.value.isEqual(profile.value) }) {
                target.socialProfiles.append(CNLabeledValue(label: profile.label, value: profile.value))
            }
            if target.birthday == nil { target.birthday = source.birthday }
            if target.nickname.isEmpty { target.nickname = source.nickname }
            if target.middleName.isEmpty { target.middleName = source.middleName }
            if target.jobTitle.isEmpty { target.jobTitle = source.jobTitle }
            if target.departmentName.isEmpty { target.departmentName = source.departmentName }
            if target.imageData == nil, let photo = source.imageData { target.imageData = photo }
        }
    }

    private func fetchAllCNContacts() throws -> [CNContact] {
        let keys: [CNKeyDescriptor] = [
            CNContactVCardSerialization.descriptorForRequiredKeys(),
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor,
            CNContactPostalAddressesKey as CNKeyDescriptor,
            CNContactUrlAddressesKey as CNKeyDescriptor,
            CNContactSocialProfilesKey as CNKeyDescriptor,
            CNContactBirthdayKey as CNKeyDescriptor,
            CNContactNicknameKey as CNKeyDescriptor,
            CNContactMiddleNameKey as CNKeyDescriptor,
            CNContactJobTitleKey as CNKeyDescriptor,
            CNContactDepartmentNameKey as CNKeyDescriptor,
            CNContactImageDataKey as CNKeyDescriptor
        ]
        let req = CNContactFetchRequest(keysToFetch: keys)
        var list: [CNContact] = []
        try store.enumerateContacts(with: req) { contact, _ in
            list.append(contact)
        }
        return list
    }

    private static func mapToRecord(_ cn: CNContact) -> ContactRecord {
        ContactRecord(
            id: cn.identifier,
            givenName: cn.givenName,
            familyName: cn.familyName,
            organizationName: cn.organizationName,
            phoneNumbers: cn.phoneNumbers.map { $0.value.stringValue },
            emailAddresses: cn.emailAddresses.map { $0.value as String },
            hasSupplementalFields: !cn.postalAddresses.isEmpty
                || !cn.urlAddresses.isEmpty
                || !cn.socialProfiles.isEmpty
                || cn.birthday != nil
                || cn.imageData != nil
        )
    }
}
