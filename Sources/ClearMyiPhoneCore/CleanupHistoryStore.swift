import Foundation

public enum CleanupActionKind: String, Codable, Sendable, CaseIterable {
    case photoDeclutter = "Photo Declutter"
    case swipeDeclutter = "Swipe Declutter"
    case videoCompression = "HEVC Video Compression"
    case photoSqueeze = "Photo & Image Squeeze"
    case livePhotoStillConversion = "Live Photo → Still"
    case filesCleanup = "Files & Downloads Cleanup"

    public var symbolName: String {
        switch self {
        case .photoDeclutter: return "sparkles.rectangle.stack.fill"
        case .swipeDeclutter: return "hand.draw.fill"
        case .videoCompression: return "film.circle.fill"
        case .photoSqueeze: return "photo.badge.arrow.down.fill"
        case .livePhotoStillConversion: return "livephoto.slash"
        case .filesCleanup: return "folder.fill.badge.minus"
        }
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .photoDeclutter: return AppLocalizer.string(.cleanupKindPhotoDeclutter, locale: locale)
        case .swipeDeclutter: return AppLocalizer.string(.cleanupKindSwipeDeclutter, locale: locale)
        case .videoCompression: return AppLocalizer.string(.cleanupKindVideoCompression, locale: locale)
        case .photoSqueeze: return AppLocalizer.string(.cleanupKindPhotoSqueeze, locale: locale)
        case .livePhotoStillConversion: return AppLocalizer.string(.cleanupKindLiveToStill, locale: locale)
        case .filesCleanup: return AppLocalizer.string(.cleanupKindFilesCleanup, locale: locale)
        }
    }
}

public struct QuarantinedFileRecord: Codable, Hashable, Sendable {
    public let quarantinedFileName: String
    public let originalPath: String
    public let byteSize: Int64
    public let generatedReplacementPath: String?

    public init(
        quarantinedFileName: String,
        originalPath: String,
        byteSize: Int64,
        generatedReplacementPath: String? = nil
    ) {
        self.quarantinedFileName = quarantinedFileName
        self.originalPath = originalPath
        self.byteSize = byteSize
        self.generatedReplacementPath = generatedReplacementPath
    }
}

public enum CleanupRecoveryStatus: Codable, Hashable, Sendable {
    case iosRecentlyDeleted(expiresAt: Date)
    case quarantinedFiles(files: [QuarantinedFileRecord])
    case restored(restoredAt: Date)
    case optimizedCopySaved
    case demoSimulated

    public func badgeLabel(referenceDate: Date = Date()) -> String {
        localizedBadgeLabel(in: .en, referenceDate: referenceDate)
    }

    public func localizedBadgeLabel(in locale: AppLocale, referenceDate: Date = Date()) -> String {
        switch self {
        case .iosRecentlyDeleted(let expiresAt):
            let remainingDays = max(0, Int(ceil(expiresAt.timeIntervalSince(referenceDate) / 86_400.0)))
            if remainingDays > 0 {
                return AppLocalizer.format(.recoveryBadgeRecentlyDeletedDaysLeft, locale: locale, remainingDays)
            }
            return AppLocalizer.string(.recoveryBadgeRecentlyDeletedExpired, locale: locale)
        case .quarantinedFiles(let files):
            return AppLocalizer.format(.recoveryBadgeQuarantinedCount, locale: locale, files.count)
        case .restored:
            return AppLocalizer.string(.recoveryBadgeRestored, locale: locale)
        case .optimizedCopySaved:
            return AppLocalizer.string(.recoveryBadgeOptimizedCopySaved, locale: locale)
        case .demoSimulated:
            return AppLocalizer.string(.recoveryBadgeDemoSimulated, locale: locale)
        }
    }

    public var canRestoreInApp: Bool {
        if case .quarantinedFiles(let files) = self {
            return !files.isEmpty
        }
        return false
    }
}

public struct CleanupHistoryEntry: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let timestamp: Date
    public let kind: CleanupActionKind
    public let itemCount: Int
    public let bytesFreed: Int64
    public let itemTitles: [String]
    public var recoveryStatus: CleanupRecoveryStatus

    public init(
        id: String = UUID().uuidString,
        timestamp: Date = Date(),
        kind: CleanupActionKind,
        itemCount: Int,
        bytesFreed: Int64,
        itemTitles: [String],
        recoveryStatus: CleanupRecoveryStatus
    ) {
        self.id = id
        self.timestamp = timestamp
        self.kind = kind
        self.itemCount = max(0, itemCount)
        self.bytesFreed = max(0, bytesFreed)
        self.itemTitles = itemTitles
        self.recoveryStatus = recoveryStatus
    }

    public func localizedItemTitle(_ rawTitle: String, in locale: AppLocale) -> String {
        DemoLocalization.localizedHistoryItemTitle(rawTitle, locale: locale)
    }
}

/// Persistent local JSON ledger recording every cleanup batch, managing 1-tap File Quarantine restores,
/// and exporting human-readable `.txt` cleanup audit logs.
public final class CleanupHistoryStore: @unchecked Sendable {
    private let lock = NSLock()
    public let storageURL: URL
    public let quarantineDirectoryURL: URL
    private var records: [CleanupHistoryEntry] = []

    public init(storageURL: URL? = nil, quarantineDirectoryURL: URL? = nil) {
        let baseFolder: URL = {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let dir = appSupport.appendingPathComponent("ClearMyiPhone", isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return dir
        }()

        self.storageURL = storageURL ?? baseFolder.appendingPathComponent("cleanup_history.json")
        self.quarantineDirectoryURL = quarantineDirectoryURL ?? baseFolder.appendingPathComponent("FileQuarantine", isDirectory: true)
        try? FileManager.default.createDirectory(at: self.quarantineDirectoryURL, withIntermediateDirectories: true)
        loadFromDisk()
    }

    public var entries: [CleanupHistoryEntry] {
        lock.lock()
        defer { lock.unlock() }
        return records.sorted { $0.timestamp > $1.timestamp }
    }

    public var totalLifetimeBytesFreed: Int64 {
        lock.lock()
        defer { lock.unlock() }
        return records.reduce(0) { sum, entry in
            if case .restored = entry.recoveryStatus {
                return sum
            }
            return sum + entry.bytesFreed
        }
    }

    @discardableResult
    public func record(
        kind: CleanupActionKind,
        itemCount: Int,
        bytesFreed: Int64,
        itemTitles: [String],
        recoveryStatus: CleanupRecoveryStatus,
        timestamp: Date = Date()
    ) -> CleanupHistoryEntry {
        let entry = CleanupHistoryEntry(
            timestamp: timestamp,
            kind: kind,
            itemCount: itemCount,
            bytesFreed: bytesFreed,
            itemTitles: Array(itemTitles.prefix(50)),
            recoveryStatus: recoveryStatus
        )
        lock.lock()
        records.insert(entry, at: 0)
        if records.count > 200 {
            records = Array(records.prefix(200))
        }
        let snapshot = records
        lock.unlock()
        saveToDisk(snapshot)
        return entry
    }

    public func replaceAllForDemo(_ demoEntries: [CleanupHistoryEntry]) {
        lock.lock()
        records = demoEntries.sorted { $0.timestamp > $1.timestamp }
        lock.unlock()
    }

    /// Moves files into local quarantine instead of irreversible deletion so users can restore them in 1 tap.
    public func quarantineAndRecordFiles(_ items: [FileClutterItem], timestamp: Date = Date()) -> CleanupHistoryEntry? {
        try? FileManager.default.createDirectory(at: quarantineDirectoryURL, withIntermediateDirectories: true)
        var quarantined: [QuarantinedFileRecord] = []
        var titles: [String] = []
        var freedBytes: Int64 = 0

        for item in items {
            let uniqueName = "\(UUID().uuidString.prefix(8))-\(item.fileName)"
            let destURL = quarantineDirectoryURL.appendingPathComponent(uniqueName)
            if (try? FileManager.default.moveItem(at: item.url, to: destURL)) != nil {
                quarantined.append(
                    QuarantinedFileRecord(
                        quarantinedFileName: uniqueName,
                        originalPath: item.url.path,
                        byteSize: item.byteSize
                    )
                )
                titles.append(item.relativePath)
                freedBytes += item.byteSize
            }
        }

        guard !quarantined.isEmpty else { return nil }
        return record(
            kind: .filesCleanup,
            itemCount: quarantined.count,
            bytesFreed: freedBytes,
            itemTitles: titles,
            recoveryStatus: .quarantinedFiles(files: quarantined),
            timestamp: timestamp
        )
    }

    /// Quarantines the uncompressed original file of an ImageIO squeeze operation for 1-tap restore.
    public func quarantineSqueezedFile(
        sourceURL: URL,
        displayLabel: String,
        beforeBytes: Int64,
        afterBytes: Int64,
        generatedReplacementPath: String?,
        timestamp: Date = Date()
    ) -> CleanupHistoryEntry? {
        try? FileManager.default.createDirectory(at: quarantineDirectoryURL, withIntermediateDirectories: true)
        let uniqueName = "\(UUID().uuidString.prefix(8))-\(sourceURL.lastPathComponent)"
        let destURL = quarantineDirectoryURL.appendingPathComponent(uniqueName)
        guard (try? FileManager.default.moveItem(at: sourceURL, to: destURL)) != nil else {
            return nil
        }
        let qRecord = QuarantinedFileRecord(
            quarantinedFileName: uniqueName,
            originalPath: sourceURL.path,
            byteSize: beforeBytes,
            generatedReplacementPath: generatedReplacementPath
        )
        return record(
            kind: .photoSqueeze,
            itemCount: 1,
            bytesFreed: max(0, beforeBytes - afterBytes),
            itemTitles: [displayLabel],
            recoveryStatus: .quarantinedFiles(files: [qRecord]),
            timestamp: timestamp
        )
    }

    /// Restores quarantined files back to their original folder paths in 1 tap.
    @discardableResult
    public func restoreQuarantinedEntry(id: String, restoredAt: Date = Date()) -> Int {
        lock.lock()
        guard let idx = records.firstIndex(where: { $0.id == id }) else {
            lock.unlock()
            return 0
        }
        let entry = records[idx]
        lock.unlock()

        if case .demoSimulated = entry.recoveryStatus {
            lock.lock()
            records[idx].recoveryStatus = .restored(restoredAt: restoredAt)
            let snap = records
            lock.unlock()
            saveToDisk(snap)
            return entry.itemCount
        }

        guard case .quarantinedFiles(let files) = entry.recoveryStatus else {
            return 0
        }

        var restoredCount = 0
        for q in files {
            let srcURL = quarantineDirectoryURL.appendingPathComponent(q.quarantinedFileName)
            let dstURL = URL(fileURLWithPath: q.originalPath)
            try? FileManager.default.createDirectory(at: dstURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: srcURL.path) {
                try? FileManager.default.removeItem(at: dstURL)
                if (try? FileManager.default.moveItem(at: srcURL, to: dstURL)) != nil {
                    if let replacement = q.generatedReplacementPath,
                       replacement != q.originalPath {
                        try? FileManager.default.removeItem(atPath: replacement)
                    }
                    restoredCount += 1
                }
            }
        }

        if restoredCount > 0 {
            lock.lock()
            if let refreshIdx = records.firstIndex(where: { $0.id == id }) {
                records[refreshIdx].recoveryStatus = .restored(restoredAt: restoredAt)
            }
            let snap = records
            lock.unlock()
            saveToDisk(snap)
        }
        return restoredCount
    }

    /// Formats the cleanup ledger into a clean plain-text `.txt` report for `ShareLink` export.
    public func exportPlainTextLog(referenceDate: Date = Date(), locale: AppLocale = .en) -> String {
        let currentEntries = entries
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]

        let totalBytesStr = ByteFormatting.string(fromByteCount: totalLifetimeBytesFreed, locale: locale)
        var lines: [String] = [
            AppLocalizer.string(.logAuditHeaderTitle, locale: locale),
            AppLocalizer.format(.logAuditGeneratedLine, locale: locale, isoFormatter.string(from: referenceDate)),
            AppLocalizer.format(.logAuditLifetimeReclaimedLine, locale: locale, totalBytesStr),
            AppLocalizer.format(.logAuditTotalBatchesLine, locale: locale, currentEntries.count),
            String(repeating: "=", count: 56)
        ]

        if currentEntries.isEmpty {
            lines.append(AppLocalizer.string(.logAuditNoEntriesLine, locale: locale))
        } else {
            for entry in currentEntries {
                lines.append("")
                lines.append("[\(isoFormatter.string(from: entry.timestamp))] \(entry.kind.localizedTitle(in: locale))")
                lines.append(AppLocalizer.format(
                    .logAuditItemsAndReclaimedLine,
                    locale: locale,
                    entry.itemCount,
                    ByteFormatting.string(fromByteCount: entry.bytesFreed, locale: locale)
                ))
                lines.append(AppLocalizer.format(
                    .logAuditRecoveryLine,
                    locale: locale,
                    entry.recoveryStatus.localizedBadgeLabel(in: locale, referenceDate: referenceDate)
                ))
                for title in entry.itemTitles {
                    lines.append("  - \(entry.localizedItemTitle(title, in: locale))")
                }
            }
        }

        lines.append("")
        return lines.joined(separator: "\n")
    }

    public func writeExportLogFile(referenceDate: Date = Date(), locale: AppLocale = .en) throws -> URL {
        let text = exportPlainTextLog(referenceDate: referenceDate, locale: locale)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhone-Cleanup-Log.txt")
        try Data(text.utf8).write(to: url, options: [.atomic])
        return url
    }

    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: storageURL),
              let decoded = try? JSONDecoder().decode([CleanupHistoryEntry].self, from: data)
        else {
            return
        }
        lock.lock()
        records = decoded
        lock.unlock()
    }

    private func saveToDisk(_ snapshot: [CleanupHistoryEntry]) {
        try? FileManager.default.createDirectory(at: storageURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: storageURL, options: [.atomic])
    }
}
