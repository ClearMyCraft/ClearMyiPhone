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

            if mutablePrimary.givenName.isEmpty { mutablePrimary.givenName = preview.givenName }
            if mutablePrimary.familyName.isEmpty { mutablePrimary.familyName = preview.familyName }
            if mutablePrimary.organizationName.isEmpty { mutablePrimary.organizationName = preview.organizationName }

            mutablePrimary.phoneNumbers = preview.mergedPhones.map {
                CNLabeledValue(label: CNLabelPhoneNumberMobile, value: CNPhoneNumber(stringValue: $0))
            }
            mutablePrimary.emailAddresses = preview.mergedEmails.map {
                CNLabeledValue(label: CNLabelHome, value: $0 as NSString)
            }
            saveRequest.update(mutablePrimary)

            for redundantID in preview.redundantContactIDs {
                if let dup = byID[redundantID], let mutableDup = dup.mutableCopy() as? CNMutableContact {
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

    /// Restores contacts from a saved `.vcf` snapshot into `CNContactStore`.
    public func restoreContacts(from backup: ContactsBackupItem) throws -> Int {
        let data = try Data(contentsOf: backup.fileURL)
        let parsed = try CNContactVCardSerialization.contacts(with: data)
        guard !parsed.isEmpty else { return 0 }

        let saveRequest = CNSaveRequest()
        for contact in parsed {
            if let mutable = contact.mutableCopy() as? CNMutableContact {
                saveRequest.add(mutable, toContainerWithIdentifier: nil)
            }
        }
        try store.execute(saveRequest)
        return parsed.count
    }

    private func fetchAllCNContacts() throws -> [CNContact] {
        let keys: [CNKeyDescriptor] = [
            CNContactVCardSerialization.descriptorForRequiredKeys(),
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor,
            CNContactPostalAddressesKey as CNKeyDescriptor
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
        )
    }
}
