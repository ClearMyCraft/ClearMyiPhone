import Foundation
import Testing
@testable import ClearMyiPhoneCore

@Suite("ClearMyiPhone System Data Explainer, Cleanup History, Storage Trends & Schedules")
struct ClearMyiPhoneTransparencyAndTrendsTests {

    @Test("Every DeclutterCategory and FileClutterReason exposes a clear non-empty Why This Is Safe explanation")
    func safetyReasonCoverage() {
        for category in DeclutterCategory.allCases {
            #expect(!category.safetyReason.isEmpty)
            #expect(category.safetyReason.contains("30 days"))
        }

        for reason in FileClutterReason.allCases {
            #expect(!reason.safetyReason.isEmpty)
            #expect(reason.safetyReason.lowercased().contains("restore"))
        }
    }

    @Test("SystemDataExplainer splits iOS System Data into named buckets and detects 35 GB+ runaway cache bloat vs healthy footprints")
    func systemDataExplainerAndBugThresholdDetection() {
        let components = SystemDataExplainer.components()
        #expect(components.count == 6)
        #expect(components.contains { $0.scope == .cleanableInApp })
        #expect(components.contains { $0.scope == .requiresIOSSettings })

        let healthySnap = StorageSnapshot(
            totalBytes: 256_000_000_000,
            usedBytes: 120_000_000_000,
            availableImportantBytes: 136_000_000_000,
            availableOpportunisticBytes: 132_000_000_000,
            purgeableSystemBytes: 4_000_000_000,
            thermalLevel: .nominal,
            isLowPowerModeEnabled: false
        )
        let healthyDiag = SystemDataExplainer.diagnose(snapshot: healthySnap, explicitSystemDataOverheadBytes: 14_000_000_000)
        #expect(healthyDiag.severity == .healthy)
        #expect(!healthyDiag.isAnomalous)

        let heavyPurgeSnap = StorageSnapshot(
            totalBytes: 256_000_000_000,
            usedBytes: 190_000_000_000,
            availableImportantBytes: 66_000_000_000,
            availableOpportunisticBytes: 50_000_000_000,
            purgeableSystemBytes: 16_000_000_000,
            thermalLevel: .nominal,
            isLowPowerModeEnabled: false
        )
        let stagingDiag = SystemDataExplainer.diagnose(snapshot: heavyPurgeSnap, explicitSystemDataOverheadBytes: 22_000_000_000)
        #expect(stagingDiag.severity == .elevatedPurgeableStaging)
        #expect(stagingDiag.isAnomalous)

        let runawayDiag = SystemDataExplainer.diagnose(
            snapshot: DemoLibrary.storageSnapshot(),
            explicitSystemDataOverheadBytes: DemoLibrary.demoSystemDataOverheadBytes
        )
        #expect(runawayDiag.severity == .runawaySystemDataCacheBug)
        #expect(runawayDiag.isAnomalous)
        #expect(runawayDiag.remediationSteps.count == 3)
    }

    @Test("CleanupHistoryStore persists batches, quarantines and restores real files in 1 tap, and exports plain-text .txt audit logs")
    func cleanupHistoryPersistenceQuarantineRestoreAndLogExport() throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneHistoryTest-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let ledgerURL = tempRoot.appendingPathComponent("history.json")
        let quarantineURL = tempRoot.appendingPathComponent("Quarantine", isDirectory: true)
        let downloadsDir = tempRoot.appendingPathComponent("Downloads", isDirectory: true)
        try FileManager.default.createDirectory(at: downloadsDir, withIntermediateDirectories: true)

        let sampleFileURL = downloadsDir.appendingPathComponent("StaleArchive.zip")
        let originalBytes = Data(repeating: 0x5A, count: 4096)
        try originalBytes.write(to: sampleFileURL)

        let clutterItem = FileClutterItem(
            id: sampleFileURL.path,
            url: sampleFileURL,
            relativePath: "Downloads/StaleArchive.zip",
            fileName: "StaleArchive.zip",
            byteSize: Int64(originalBytes.count),
            modifiedAt: Date().addingTimeInterval(-86_400 * 90),
            reasons: [.staleDownload]
        )

        let store = CleanupHistoryStore(storageURL: ledgerURL, quarantineDirectoryURL: quarantineURL)
        let now = Date(timeIntervalSince1970: 1_765_500_000)

        _ = store.record(
            kind: .photoDeclutter,
            itemCount: 5,
            bytesFreed: 250_000_000,
            itemTitles: ["BurstPhoto1.HEIC", "Screenshot2.PNG"],
            recoveryStatus: .iosRecentlyDeleted(expiresAt: now.addingTimeInterval(86_400 * 30)),
            timestamp: now
        )

        let quarantinedEntry = try #require(store.quarantineAndRecordFiles([clutterItem], timestamp: now.addingTimeInterval(10)))
        #expect(!FileManager.default.fileExists(atPath: sampleFileURL.path))
        #expect(quarantinedEntry.recoveryStatus.canRestoreInApp)
        #expect(store.totalLifetimeBytesFreed == 250_000_000 + Int64(originalBytes.count))

        // Reload store from disk and verify JSON persistence + .txt log export
        let reloaded = CleanupHistoryStore(storageURL: ledgerURL, quarantineDirectoryURL: quarantineURL)
        #expect(reloaded.entries.count == 2)

        let logText = reloaded.exportPlainTextLog(referenceDate: now.addingTimeInterval(86_400 * 3))
        #expect(logText.contains("ClearMyiPhone Local Cleanup Audit Log"))
        #expect(logText.contains("Photo Declutter"))
        #expect(logText.contains("Downloads/StaleArchive.zip"))
        #expect(logText.contains("27d left"))

        // 1-tap restore moves quarantined file back to original path and deducts restored bytes from net lifetime total
        let restoredCount = reloaded.restoreQuarantinedEntry(id: quarantinedEntry.id, restoredAt: now.addingTimeInterval(60))
        #expect(restoredCount == 1)
        #expect(FileManager.default.fileExists(atPath: sampleFileURL.path))
        #expect(try Data(contentsOf: sampleFileURL) == originalBytes)
        #expect(reloaded.totalLifetimeBytesFreed == 250_000_000)
    }

    @Test("StorageTrendStore persists scan snapshots and computes What Grew Since Last Scan category deltas")
    func storageTrendCategoryDeltas() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneTrendTest-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let store = StorageTrendStore(storageURL: tempDir.appendingPathComponent("trends.json"))
        let demoSnaps = DemoLibrary.storageTrendSnapshots()
        for s in demoSnaps {
            store.appendSnapshot(s)
        }

        let reloaded = StorageTrendStore(storageURL: tempDir.appendingPathComponent("trends.json"))
        #expect(reloaded.snapshots.count == 5)

        let comp = try #require(reloaded.latestComparison)
        #expect(comp.freeSpaceDeltaBytes == -1_800_000_000)

        let videoDelta = try #require(comp.categoryDeltas.first { $0.categoryName == "4K Videos" })
        #expect(videoDelta.didGrow)
        #expect(videoDelta.deltaBytes == 1_800_000_000)
        #expect(videoDelta.formattedSignedDelta == "+1.8 GB")

        let screenshotDelta = try #require(comp.categoryDeltas.first { $0.categoryName == "Screenshots" })
        #expect(!screenshotDelta.didGrow)
        #expect(screenshotDelta.deltaBytes == -940_000_000)
        #expect(screenshotDelta.formattedSignedDelta == "-940 MB")
    }

    @Test("ScanScheduleEvaluator triggers low-storage alerts only when free bytes drop below user threshold")
    func lowStorageThresholdEvaluation() {
        let below = ScanScheduleEvaluator.evaluateLowStorage(
            freeBytes: 7_400_000_000,
            threshold: .gb10,
            estimatedReclaimableBytes: 18_400_000_000
        )
        #expect(below.shouldAlert)
        #expect(below.alertBody.contains("18.4 GB"))

        let above = ScanScheduleEvaluator.evaluateLowStorage(
            freeBytes: 41_400_000_000,
            threshold: .gb20,
            estimatedReclaimableBytes: 18_400_000_000
        )
        #expect(!above.shouldAlert)

        let disabled = ScanScheduleEvaluator.evaluateLowStorage(
            freeBytes: 1_000_000_000,
            threshold: .off,
            estimatedReclaimableBytes: 18_400_000_000
        )
        #expect(!disabled.shouldAlert)
    }
}
