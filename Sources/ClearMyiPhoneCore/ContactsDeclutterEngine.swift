import Foundation

public struct ContactRecord: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let givenName: String
    public let familyName: String
    public let organizationName: String
    public let phoneNumbers: [String]
    public let emailAddresses: [String]
    /// `true` when the card holds anything besides name, organization, phone and email
    /// (an address, birthday, photo, web page and so on).
    public let hasSupplementalFields: Bool

    public init(
        id: String,
        givenName: String,
        familyName: String,
        organizationName: String = "",
        phoneNumbers: [String] = [],
        emailAddresses: [String] = [],
        hasSupplementalFields: Bool = false
    ) {
        self.id = id
        self.givenName = givenName
        self.familyName = familyName
        self.organizationName = organizationName
        self.phoneNumbers = phoneNumbers
        self.emailAddresses = emailAddresses
        self.hasSupplementalFields = hasSupplementalFields
    }

    public var displayName: String {
        localizedDisplayName(in: .en)
    }

    public func localizedDisplayName(in locale: AppLocale) -> String {
        let full = "\(givenName) \(familyName)".trimmingCharacters(in: .whitespacesAndNewlines)
        if !full.isEmpty { return full }
        let org = organizationName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !org.isEmpty { return org }
        if let phone = phoneNumbers.first, !phone.isEmpty { return phone }
        if let email = emailAddresses.first, !email.isEmpty { return email }
        return AppLocalizer.string(.contactUnnamedPlaceholder, locale: locale)
    }

    public var completenessScore: Int {
        var score = 0
        if !givenName.trimmingCharacters(in: .whitespaces).isEmpty { score += 3 }
        if !familyName.trimmingCharacters(in: .whitespaces).isEmpty { score += 3 }
        if !organizationName.trimmingCharacters(in: .whitespaces).isEmpty { score += 2 }
        score += phoneNumbers.count * 2
        score += emailAddresses.count * 2
        if hasSupplementalFields { score += 2 }
        return score
    }
}

public struct MergedContactPreview: Hashable, Sendable {
    public let primaryContactID: String
    public let redundantContactIDs: [String]
    public let givenName: String
    public let familyName: String
    public let organizationName: String
    public let mergedPhones: [String]
    public let mergedEmails: [String]

    public init(
        primaryContactID: String,
        redundantContactIDs: [String],
        givenName: String,
        familyName: String,
        organizationName: String,
        mergedPhones: [String],
        mergedEmails: [String]
    ) {
        self.primaryContactID = primaryContactID
        self.redundantContactIDs = redundantContactIDs
        self.givenName = givenName
        self.familyName = familyName
        self.organizationName = organizationName
        self.mergedPhones = mergedPhones
        self.mergedEmails = mergedEmails
    }

    public var displayName: String {
        localizedDisplayName(in: .en)
    }

    public func localizedDisplayName(in locale: AppLocale) -> String {
        let full = "\(givenName) \(familyName)".trimmingCharacters(in: .whitespacesAndNewlines)
        if !full.isEmpty { return full }
        if !organizationName.isEmpty { return organizationName }
        return AppLocalizer.string(.contactMergedPlaceholder, locale: locale)
    }
}

public enum ContactDuplicateMatchKind: String, Codable, Sendable, Hashable, CaseIterable {
    case sharedPhone
    case sharedEmail
    case identicalName
    case duplicateFields

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .sharedPhone: return AppLocalizer.string(.contactMatchSharedPhone, locale: locale)
        case .sharedEmail: return AppLocalizer.string(.contactMatchSharedEmail, locale: locale)
        case .identicalName: return AppLocalizer.string(.contactMatchIdenticalName, locale: locale)
        case .duplicateFields: return AppLocalizer.string(.contactMatchDuplicateFields, locale: locale)
        }
    }
}

public struct ContactDuplicateCluster: Identifiable, Hashable, Sendable {
    public let id: String
    public let matchReason: String
    public let matchKind: ContactDuplicateMatchKind
    public let contacts: [ContactRecord]
    public let mergedPreview: MergedContactPreview

    public init(
        id: String,
        matchReason: String,
        matchKind: ContactDuplicateMatchKind = .duplicateFields,
        contacts: [ContactRecord],
        mergedPreview: MergedContactPreview
    ) {
        self.id = id
        self.matchReason = matchReason
        self.matchKind = matchKind
        self.contacts = contacts
        self.mergedPreview = mergedPreview
    }

    public func localizedMatchReason(in locale: AppLocale) -> String {
        matchKind.localizedTitle(in: locale)
    }
}

public enum IncompleteContactReason: String, Codable, Sendable, Hashable, CaseIterable {
    case missingName = "Missing Name"
    case missingPhoneAndEmail = "No Phone or Email"

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .missingName: return AppLocalizer.string(.contactIncompleteMissingName, locale: locale)
        case .missingPhoneAndEmail: return AppLocalizer.string(.contactIncompleteMissingReachability, locale: locale)
        }
    }
}

public struct IncompleteContactFinding: Identifiable, Hashable, Sendable {
    public let id: String
    public let contact: ContactRecord
    public let reason: IncompleteContactReason

    public init(contact: ContactRecord, reason: IncompleteContactReason) {
        self.id = contact.id
        self.contact = contact
        self.reason = reason
    }
}

public struct ContactsDeclutterReport: Sendable, Equatable {
    public let duplicateClusters: [ContactDuplicateCluster]
    public let incompleteContacts: [IncompleteContactFinding]

    public init(
        duplicateClusters: [ContactDuplicateCluster],
        incompleteContacts: [IncompleteContactFinding]
    ) {
        self.duplicateClusters = duplicateClusters
        self.incompleteContacts = incompleteContacts
    }

    /// Cards with no phone, no email and nothing else worth keeping. Only these are ever offered for removal:
    /// a nameless card that still holds a phone number is listed for review but never deleted.
    public var removableEmptyShells: [IncompleteContactFinding] {
        incompleteContacts.filter { finding in
            !finding.contact.hasSupplementalFields
                && finding.contact.phoneNumbers.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty }
                && finding.contact.emailAddresses.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty }
        }
    }

    public var redundantDuplicateCount: Int {
        duplicateClusters.reduce(0) { $0 + $1.mergedPreview.redundantContactIDs.count }
    }
}

public struct ContactsBackupItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let fileURL: URL
    public let fileName: String
    public let createdAt: Date
    public let byteSize: Int64
    public let contactCount: Int

    public init(
        id: String,
        fileURL: URL,
        fileName: String,
        createdAt: Date,
        byteSize: Int64,
        contactCount: Int
    ) {
        self.id = id
        self.fileURL = fileURL
        self.fileName = fileName
        self.createdAt = createdAt
        self.byteSize = byteSize
        self.contactCount = contactCount
    }
}

public enum ContactsBackupError: Error, LocalizedError, Sendable, Equatable {
    case emptyVCardPayload
    case invalidVCardFormat

    public func localizedDescription(in locale: AppLocale) -> String {
        switch self {
        case .emptyVCardPayload:
            return AppLocalizer.string(.errorContactsEmptyVCard, locale: locale)
        case .invalidVCardFormat:
            return AppLocalizer.string(.errorContactsInvalidVCard, locale: locale)
        }
    }

    public var errorDescription: String? {
        localizedDescription(in: AppLocalizer.currentSavedOrSystemLocale())
    }
}

/// Manages mandatory timestamped `.vcf` vCard recovery snapshots before any contact merge or deletion executes.
public final class ContactsBackupVault: @unchecked Sendable {
    public let directoryURL: URL

    public init(directoryURL: URL? = nil) {
        if let directoryURL {
            self.directoryURL = directoryURL
        } else {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            self.directoryURL = docs.appendingPathComponent("ContactsBackups", isDirectory: true)
        }
        try? FileManager.default.createDirectory(at: self.directoryURL, withIntermediateDirectories: true)
    }

    @discardableResult
    public func saveSnapshot(
        vcardData: Data,
        contactCount: Int,
        timestamp: Date = Date()
    ) throws -> ContactsBackupItem {
        guard !vcardData.isEmpty else {
            throw ContactsBackupError.emptyVCardPayload
        }
        let previewText = String(decoding: vcardData.prefix(256), as: UTF8.self)
        guard previewText.contains("BEGIN:VCARD") else {
            throw ContactsBackupError.invalidVCardFormat
        }

        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let stamp = formatter.string(from: timestamp)
        let uniqueSuffix = String(UUID().uuidString.prefix(6)).lowercased()
        let fileName = "ClearMyiPhone-Contacts-\(stamp)-c\(contactCount)-\(uniqueSuffix).vcf"
        let fileURL = directoryURL.appendingPathComponent(fileName)

        try vcardData.write(to: fileURL, options: [.atomic])

        return ContactsBackupItem(
            id: fileName,
            fileURL: fileURL,
            fileName: fileName,
            createdAt: timestamp,
            byteSize: Int64(vcardData.count),
            contactCount: contactCount
        )
    }

    public func listBackups() -> [ContactsBackupItem] {
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: [.fileSizeKey, .creationDateKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        return urls
            .filter { $0.pathExtension.lowercased() == "vcf" }
            .compactMap { url -> ContactsBackupItem? in
                let values = try? url.resourceValues(forKeys: [.fileSizeKey, .creationDateKey, .contentModificationDateKey])
                let size = Int64(values?.fileSize ?? 0)
                guard size > 0 else { return nil }
                let date = values?.creationDate ?? values?.contentModificationDate ?? Date()
                let count = Self.parseContactCount(fromFileName: url.lastPathComponent, fileURL: url)
                return ContactsBackupItem(
                    id: url.lastPathComponent,
                    fileURL: url,
                    fileName: url.lastPathComponent,
                    createdAt: date,
                    byteSize: size,
                    contactCount: count
                )
            }
            .sorted { $0.createdAt > $1.createdAt }
    }

    private static func parseContactCount(fromFileName name: String, fileURL: URL) -> Int {
        if let range = name.range(of: "-c"),
           let endDash = name[range.upperBound...].firstIndex(of: "-"),
           let parsed = Int(name[range.upperBound..<endDash]) {
            return parsed
        }
        if let data = try? Data(contentsOf: fileURL),
           let text = String(data: data, encoding: .utf8) {
            return max(1, text.components(separatedBy: "BEGIN:VCARD").count - 1)
        }
        return 1
    }
}

/// Pure Swift 6 contact normalization, duplicate clustering, safe merge previewer, and vCard fallback serializer.
public enum ContactsDeclutterEngine {
    /// Normalizes phone strings to comparable digits (matching national 10-digit suffix for US/NANP `+1` numbers).
    public static func normalizePhone(_ raw: String) -> String {
        let digits = raw.filter(\.isWholeNumber)
        guard digits.count >= 7 else { return "" }
        if digits.count == 11 && digits.hasPrefix("1") {
            return String(digits.dropFirst())
        }
        if digits.count > 10 {
            return String(digits.suffix(10))
        }
        return digits
    }

    /// Identifies a number while merging. Short codes and extensions are too short to match people on, but they still
    /// have to survive the merge.
    public static func phoneMergeKey(_ raw: String) -> String {
        let normalized = normalizePhone(raw)
        return normalized.isEmpty ? raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() : normalized
    }

    public static func normalizeEmail(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    public static func normalizeName(_ given: String, _ family: String) -> String {
        let combined = "\(given) \(family)"
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
            .lowercased()
        return combined
    }

    /// Whether two cards could belong to the same person, going by name alone: one has no name, or one name is
    /// contained in the other ("Jordan" and "Jordan Patel"). "Anna Lee" and "Tom Lee" are not compatible.
    static func namesAreCompatible(_ lhs: ContactRecord, _ rhs: ContactRecord) -> Bool {
        let left = Set(normalizeName(lhs.givenName, lhs.familyName).split(separator: " "))
        let right = Set(normalizeName(rhs.givenName, rhs.familyName).split(separator: " "))
        return left.isEmpty || right.isEmpty || left.isSubset(of: right) || right.isSubset(of: left)
    }

    /// Positions in `backup` of the cards that are not in the address book any more, so a restore adds back only
    /// what is missing instead of a second copy of everyone.
    public static func indicesMissing(from existing: [ContactRecord], backup: [ContactRecord]) -> [Int] {
        var counts: [ContactFingerprint: Int] = [:]
        for contact in existing {
            counts[ContactFingerprint(contact), default: 0] += 1
        }
        return backup.indices.filter { index in
            let key = ContactFingerprint(backup[index])
            if let count = counts[key], count > 0 {
                counts[key] = count - 1
                return false
            }
            return true
        }
    }

    private struct ContactFingerprint: Hashable {
        let name: String
        let organization: String
        let phones: Set<String>
        let emails: Set<String>

        init(_ contact: ContactRecord) {
            name = ContactsDeclutterEngine.normalizeName(contact.givenName, contact.familyName)
            organization = contact.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            phones = Set(contact.phoneNumbers.map { $0.filter(\.isWholeNumber) })
            emails = Set(contact.emailAddresses.map { ContactsDeclutterEngine.normalizeEmail($0) })
        }
    }

    public static func analyze(contacts: [ContactRecord]) -> ContactsDeclutterReport {
        let n = contacts.count
        var incomplete: [IncompleteContactFinding] = []

        for contact in contacts {
            let hasName = !normalizeName(contact.givenName, contact.familyName).isEmpty
                || !contact.organizationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let hasReachability = !contact.phoneNumbers.filter({ !normalizePhone($0).isEmpty }).isEmpty
                || !contact.emailAddresses.filter({ !normalizeEmail($0).isEmpty }).isEmpty

            if !hasName {
                incomplete.append(IncompleteContactFinding(contact: contact, reason: .missingName))
            } else if !hasReachability && !contact.hasSupplementalFields {
                incomplete.append(IncompleteContactFinding(contact: contact, reason: .missingPhoneAndEmail))
            }
        }

        guard n >= 2 else {
            return ContactsDeclutterReport(duplicateClusters: [], incompleteContacts: incomplete)
        }

        var parent = Array(0..<n)
        func find(_ x: Int) -> Int {
            var cur = x
            while parent[cur] != cur {
                parent[cur] = parent[parent[cur]]
                cur = parent[cur]
            }
            return cur
        }
        var membersByRoot = Dictionary(uniqueKeysWithValues: (0..<n).map { ($0, [$0]) })
        /// Joins two groups only when every name in one fits every name in the other, so people who share a
        /// home phone or a family email are never merged into one card.
        func union(_ a: Int, _ b: Int) -> Bool {
            let ra = find(a)
            let rb = find(b)
            guard ra != rb else { return true }
            let left = membersByRoot[ra] ?? [ra]
            let right = membersByRoot[rb] ?? [rb]
            for l in left {
                for r in right where !namesAreCompatible(contacts[l], contacts[r]) {
                    return false
                }
            }
            parent[rb] = ra
            membersByRoot[ra] = left + right
            membersByRoot[rb] = nil
            return true
        }

        var phoneOwner: [String: [Int]] = [:]
        var emailOwner: [String: [Int]] = [:]
        var nameOwner: [String: Int] = [:]
        var kindByRoot: [Int: ContactDuplicateMatchKind] = [:]

        for idx in 0..<n {
            let c = contacts[idx]
            for rawPhone in c.phoneNumbers {
                let norm = normalizePhone(rawPhone)
                guard !norm.isEmpty else { continue }
                for prev in phoneOwner[norm] ?? [] where prev != idx && union(prev, idx) {
                    kindByRoot[find(prev)] = .sharedPhone
                }
                phoneOwner[norm, default: []].append(idx)
            }
            for rawEmail in c.emailAddresses {
                let norm = normalizeEmail(rawEmail)
                guard !norm.isEmpty else { continue }
                for prev in emailOwner[norm] ?? [] where prev != idx && union(prev, idx) {
                    if kindByRoot[find(prev)] == nil {
                        kindByRoot[find(prev)] = .sharedEmail
                    }
                }
                emailOwner[norm, default: []].append(idx)
            }
            let normName = normalizeName(c.givenName, c.familyName)
            if normName.count >= 3 {
                if let prev = nameOwner[normName] {
                    if union(prev, idx), kindByRoot[find(prev)] == nil {
                        kindByRoot[find(prev)] = .identicalName
                    }
                } else {
                    nameOwner[normName] = idx
                }
            }
        }

        var buckets: [Int: [ContactRecord]] = [:]
        for idx in 0..<n {
            buckets[find(idx), default: []].append(contacts[idx])
        }

        var clusters: [ContactDuplicateCluster] = []
        for (root, members) in buckets where members.count >= 2 {
            let ranked = members.sorted { lhs, rhs in
                if lhs.completenessScore != rhs.completenessScore {
                    return lhs.completenessScore > rhs.completenessScore
                }
                return lhs.id < rhs.id
            }
            guard let primary = ranked.first else { continue }
            let redundantIDs = ranked.dropFirst().map(\.id)

            let bestGiven = ranked.map(\.givenName).first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) ?? ""
            let bestFamily = ranked.map(\.familyName).first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) ?? ""
            let bestOrg = ranked.map(\.organizationName).first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) ?? ""

            var seenPhones = Set<String>()
            var mergedPhones: [String] = []
            for m in ranked {
                for p in m.phoneNumbers {
                    let key = phoneMergeKey(p)
                    if !key.isEmpty && seenPhones.insert(key).inserted {
                        mergedPhones.append(p)
                    }
                }
            }

            var seenEmails = Set<String>()
            var mergedEmails: [String] = []
            for m in ranked {
                for e in m.emailAddresses {
                    let norm = normalizeEmail(e)
                    if !norm.isEmpty && seenEmails.insert(norm).inserted {
                        mergedEmails.append(e.trimmingCharacters(in: .whitespacesAndNewlines))
                    }
                }
            }

            let preview = MergedContactPreview(
                primaryContactID: primary.id,
                redundantContactIDs: redundantIDs,
                givenName: bestGiven,
                familyName: bestFamily,
                organizationName: bestOrg,
                mergedPhones: mergedPhones,
                mergedEmails: mergedEmails
            )

            let kind = kindByRoot[root] ?? .duplicateFields
            clusters.append(
                ContactDuplicateCluster(
                    id: "contact-cluster-\(primary.id)",
                    matchReason: kind.localizedTitle(in: .en),
                    matchKind: kind,
                    contacts: ranked,
                    mergedPreview: preview
                )
            )
        }

        clusters.sort { $0.contacts.count > $1.contacts.count }
        return ContactsDeclutterReport(
            duplicateClusters: clusters,
            incompleteContacts: incomplete
        )
    }

    /// Generates RFC 6350 / vCard 3.0 Data from `[ContactRecord]` (used for unit tests and Demo Mode `.vcf` snapshots;
    /// live iPhone contacts use `CNContactVCardSerialization`).
    public static func serializeVCardSnapshot(contacts: [ContactRecord]) -> Data {
        var lines: [String] = []
        for c in contacts {
            lines.append("BEGIN:VCARD")
            lines.append("VERSION:3.0")
            lines.append("N:\(escapeVCard(c.familyName));\(escapeVCard(c.givenName));;;")
            lines.append("FN:\(escapeVCard(c.displayName))")
            if !c.organizationName.isEmpty {
                lines.append("ORG:\(escapeVCard(c.organizationName))")
            }
            for phone in c.phoneNumbers {
                lines.append("TEL;TYPE=CELL:\(escapeVCard(phone))")
            }
            for email in c.emailAddresses {
                lines.append("EMAIL;TYPE=INTERNET:\(escapeVCard(email))")
            }
            lines.append("END:VCARD")
        }
        return Data(lines.joined(separator: "\r\n").utf8)
    }

    private static func escapeVCard(_ raw: String) -> String {
        raw.replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: ";", with: "\\;")
            .replacingOccurrences(of: ",", with: "\\,")
            .replacingOccurrences(of: "\n", with: "\\n")
    }
}
