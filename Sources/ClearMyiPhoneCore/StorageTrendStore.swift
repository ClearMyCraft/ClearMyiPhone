import Foundation

public struct StorageTrendSnapshot: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let capturedAt: Date
    public let freeBytes: Int64
    public let usedBytes: Int64
    public let categoryBytes: [String: Int64]

    public init(
        id: String = UUID().uuidString,
        capturedAt: Date = Date(),
        freeBytes: Int64,
        usedBytes: Int64,
        categoryBytes: [String: Int64]
    ) {
        self.id = id
        self.capturedAt = capturedAt
        self.freeBytes = max(0, freeBytes)
        self.usedBytes = max(0, usedBytes)
        self.categoryBytes = categoryBytes
    }
}

public struct CategoryGrowthDelta: Identifiable, Hashable, Sendable {
    public var id: String { categoryName }
    public let categoryName: String
    public let previousBytes: Int64
    public let currentBytes: Int64
    public let deltaBytes: Int64

    public init(categoryName: String, previousBytes: Int64, currentBytes: Int64) {
        self.categoryName = categoryName
        self.previousBytes = max(0, previousBytes)
        self.currentBytes = max(0, currentBytes)
        self.deltaBytes = self.currentBytes - self.previousBytes
    }

    public var didGrow: Bool {
        deltaBytes > 0
    }

    public var formattedSignedDelta: String {
        localizedFormattedSignedDelta(in: .en)
    }

    public func localizedCategoryName(in locale: AppLocale) -> String {
        switch categoryName {
        case "4K Videos": return AppLocalizer.string(.trendCat4KVideos, locale: locale)
        case "Screenshots": return AppLocalizer.string(.trendCatScreenshots, locale: locale)
        case "Similar & Bursts": return AppLocalizer.string(.trendCatSimilarBursts, locale: locale)
        case "Live Photos": return AppLocalizer.string(.trendCatLivePhotos, locale: locale)
        case "Blurry Shots": return AppLocalizer.string(.trendCatBlurryShots, locale: locale)
        case "Downloads & Files": return AppLocalizer.string(.trendCatDownloadsFiles, locale: locale)
        default: return categoryName
        }
    }

    public func localizedFormattedSignedDelta(in locale: AppLocale) -> String {
        if deltaBytes == 0 {
            return AppLocalizer.string(.trendNoChange, locale: locale)
        }
        let absFormatted = ByteFormatting.string(fromByteCount: abs(deltaBytes), locale: locale)
        return deltaBytes > 0 ? "+\(absFormatted)" : "-\(absFormatted)"
    }
}

public struct StorageTrendComparison: Sendable, Equatable {
    public let previousSnapshot: StorageTrendSnapshot
    public let currentSnapshot: StorageTrendSnapshot
    public let freeSpaceDeltaBytes: Int64
    public let usedSpaceDeltaBytes: Int64
    public let categoryDeltas: [CategoryGrowthDelta]

    public init(previous: StorageTrendSnapshot, current: StorageTrendSnapshot) {
        self.previousSnapshot = previous
        self.currentSnapshot = current
        self.freeSpaceDeltaBytes = current.freeBytes - previous.freeBytes
        self.usedSpaceDeltaBytes = current.usedBytes - previous.usedBytes

        let allKeys = Set(previous.categoryBytes.keys).union(current.categoryBytes.keys)
        self.categoryDeltas = allKeys
            .map { key in
                CategoryGrowthDelta(
                    categoryName: key,
                    previousBytes: previous.categoryBytes[key] ?? 0,
                    currentBytes: current.categoryBytes[key] ?? 0
                )
            }
            .filter { $0.deltaBytes != 0 }
            .sorted { lhs, rhs in
                if abs(lhs.deltaBytes) != abs(rhs.deltaBytes) {
                    return abs(lhs.deltaBytes) > abs(rhs.deltaBytes)
                }
                return lhs.categoryName < rhs.categoryName
            }
    }
}

/// Persists compact scan snapshots over time to power "What Grew Since Last Scan" deltas and free-space trend charts.
public final class StorageTrendStore: @unchecked Sendable {
    private let lock = NSLock()
    public let storageURL: URL
    private var history: [StorageTrendSnapshot] = []
    private var isShowingDemoData = false

    public init(storageURL: URL? = nil) {
        if let storageURL {
            self.storageURL = storageURL
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let folder = appSupport.appendingPathComponent("ClearMyiPhone", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.storageURL = folder.appendingPathComponent("storage_trends.json")
        }
        loadFromDisk()
    }

    public var snapshots: [StorageTrendSnapshot] {
        lock.lock()
        defer { lock.unlock() }
        return history.sorted { $0.capturedAt < $1.capturedAt }
    }

    public static func categoryBreakdown(
        report: PhotoDeclutterReport,
        filesBytes: Int64
    ) -> [String: Int64] {
        [
            "4K Videos": report.reclaimableBytes(for: .largeVideos),
            "Screenshots": report.reclaimableBytes(for: .screenshots),
            "Similar & Bursts": report.reclaimableBytes(for: .similarBursts),
            "Live Photos": report.reclaimableBytes(for: .livePhotos),
            "Blurry Shots": report.reclaimableBytes(for: .blurry),
            "Downloads & Files": max(0, filesBytes)
        ]
    }

    @discardableResult
    public func recordScanSnapshot(
        storage: StorageSnapshot,
        report: PhotoDeclutterReport,
        filesBytes: Int64,
        capturedAt: Date = Date()
    ) -> StorageTrendSnapshot {
        let snap = StorageTrendSnapshot(
            capturedAt: capturedAt,
            freeBytes: storage.availableImportantBytes,
            usedBytes: storage.usedBytes,
            categoryBytes: Self.categoryBreakdown(report: report, filesBytes: filesBytes)
        )
        appendSnapshot(snap)
        return snap
    }

    public func appendSnapshot(_ snapshot: StorageTrendSnapshot) {
        lock.lock()
        history.append(snapshot)
        history.sort { $0.capturedAt < $1.capturedAt }
        if history.count > 30 {
            history = Array(history.suffix(30))
        }
        let copy = history
        lock.unlock()
        saveToDisk(copy)
    }

    public func replaceAllForDemo(_ demoSnapshots: [StorageTrendSnapshot]) {
        lock.lock()
        isShowingDemoData = true
        history = demoSnapshots.sorted { $0.capturedAt < $1.capturedAt }
        lock.unlock()
    }

    /// Drops the sample snapshots and brings back the ones saved on disk.
    public func endDemo() {
        lock.lock()
        guard isShowingDemoData else {
            lock.unlock()
            return
        }
        isShowingDemoData = false
        history = []
        lock.unlock()
        loadFromDisk()
    }

    /// Compares the latest scan against the prior scan snapshot to show what grew and what shrank.
    public var latestComparison: StorageTrendComparison? {
        let ordered = snapshots
        guard ordered.count >= 2 else { return nil }
        return StorageTrendComparison(
            previous: ordered[ordered.count - 2],
            current: ordered[ordered.count - 1]
        )
    }

    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: storageURL),
              let decoded = try? JSONDecoder().decode([StorageTrendSnapshot].self, from: data)
        else {
            return
        }
        lock.lock()
        history = decoded.sorted { $0.capturedAt < $1.capturedAt }
        lock.unlock()
    }

    private func saveToDisk(_ snapshot: [StorageTrendSnapshot]) {
        lock.lock()
        let isDemo = isShowingDemoData
        lock.unlock()
        guard !isDemo else { return }
        try? FileManager.default.createDirectory(at: storageURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: storageURL, options: [.atomic])
    }
}
