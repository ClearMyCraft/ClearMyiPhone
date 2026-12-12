import Foundation

public enum ProtectedEntryKind: String, Codable, Sendable {
    case photoAsset
    case filePath
}

public struct ProtectedEntry: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let kind: ProtectedEntryKind
    public let label: String
    public let subtitle: String
    public let addedAt: Date

    public init(
        id: String,
        kind: ProtectedEntryKind,
        label: String,
        subtitle: String,
        addedAt: Date = Date()
    ) {
        self.id = id
        self.kind = kind
        self.label = label
        self.subtitle = subtitle
        self.addedAt = addedAt
    }
}

/// Persistent on-device vault for excluded photos (`localIdentifier`) and protected file paths so sensitive
/// IDs, receipts, screenshots, or favorite photos marked "Keep Protected" are never flagged again.
public final class ProtectedVaultStore: @unchecked Sendable {
    private let lock = NSLock()
    private let storageURL: URL
    private var entriesByID: [String: ProtectedEntry] = [:]

    public init(storageURL: URL? = nil) {
        if let storageURL {
            self.storageURL = storageURL
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let folder = appSupport.appendingPathComponent("ClearMyiPhone", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.storageURL = folder.appendingPathComponent("protected_vault.json")
        }
        loadFromDisk()
    }

    public var entries: [ProtectedEntry] {
        lock.lock()
        defer { lock.unlock() }
        return entriesByID.values.sorted { $0.addedAt > $1.addedAt }
    }

    public var protectedMediaIDs: Set<String> {
        lock.lock()
        defer { lock.unlock() }
        return Set(entriesByID.values.filter { $0.kind == .photoAsset }.map(\.id))
    }

    public var protectedFilePaths: Set<String> {
        lock.lock()
        defer { lock.unlock() }
        return Set(entriesByID.values.filter { $0.kind == .filePath }.map(\.id))
    }

    public func isProtected(id: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return entriesByID[id] != nil
    }

    public func protectMedia(_ candidate: MediaCandidate) {
        let entry = ProtectedEntry(
            id: candidate.id,
            kind: .photoAsset,
            label: candidate.title,
            subtitle: "\(candidate.formattedSize) · \(candidate.resolutionLabel)"
        )
        upsert(entry)
    }

    public func protectFile(_ item: FileClutterItem) {
        let normalized = item.url.standardizedFileURL.path
        let entry = ProtectedEntry(
            id: normalized,
            kind: .filePath,
            label: item.fileName,
            subtitle: "\(item.formattedSize) · \(item.relativePath)"
        )
        upsert(entry)
    }

    public func upsert(_ entry: ProtectedEntry) {
        lock.lock()
        entriesByID[entry.id] = entry
        let snapshot = Array(entriesByID.values)
        lock.unlock()
        saveToDisk(snapshot)
    }

    public func unprotect(id: String) {
        lock.lock()
        entriesByID.removeValue(forKey: id)
        let snapshot = Array(entriesByID.values)
        lock.unlock()
        saveToDisk(snapshot)
    }

    public func clearAll() {
        lock.lock()
        entriesByID.removeAll()
        lock.unlock()
        saveToDisk([])
    }

    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: storageURL),
              let decoded = try? JSONDecoder().decode([ProtectedEntry].self, from: data)
        else {
            return
        }
        lock.lock()
        entriesByID = Dictionary(uniqueKeysWithValues: decoded.map { ($0.id, $0) })
        lock.unlock()
    }

    private func saveToDisk(_ snapshot: [ProtectedEntry]) {
        let parent = storageURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: storageURL, options: [.atomic])
    }
}
