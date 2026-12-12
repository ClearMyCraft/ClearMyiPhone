import Foundation
import Observation
import Photos
import SwiftUI
import UIKit
import ClearMyiPhoneCore

@MainActor
@Observable
public final class AppViewModel {
    public var selectedTab: AppTab = .declutter
    public var isDemoMode: Bool = false
    public var isScanning: Bool = false
    public var scanProgress: Double = 1.0
    public var scanStageText: String = "100% local scan complete · Zero cloud uploads"
    public var hasCompletedInitialScan: Bool = false

    public var photoAuthStatus: PHAuthorizationStatus = .notDetermined
    public var rawCandidates: [MediaCandidate] = []
    public var report: PhotoDeclutterReport = PhotoDeclutterReport(
        clusters: [],
        screenshots: [],
        largeVideos: [],
        blurryShots: [],
        livePhotos: [],
        recommendedSelectedIDs: []
    )
    public var selectedMediaIDs: Set<String> = []

    // 1. Swipe Declutter Fast Photo Mode
    public var swipeEngine: SwipeDeclutterEngine = SwipeDeclutterEngine(candidates: [])
    public var isSwipeSheetPresented: Bool = false

    // 2. Hardware HEVC Video Compressor, ImageIO Photo Squeezer & Live Photo -> Still Converter
    public var isOptimizerSheetPresented: Bool = false
    public var selectedCompressionPreset: VideoCompressionPreset = .hevc1080pBalanced
    public var selectedPhotoSqueezePreset: ImageSqueezePreset = .visuallyLosslessHEIC
    public var stageOriginalsForTrashAfterOptimize: Bool = true
    public var isOptimizingMedia: Bool = false
    public var optimizerProgressText: String = ""
    public var completedOptimizations: [MediaOptimizationOutcome] = []

    // 3. Calendar Spam & Phishing Shield
    public var calendarSpamReport: CalendarSpamReport = CalendarSpamReport(
        suspiciousSubscribedCalendars: [],
        flaggedEvents: []
    )
    public var hasScannedCalendars: Bool = false

    // 4. Smart Contacts Declutter & Safe Merger (.vcf Mandatory Backup)
    public var contactsReport: ContactsDeclutterReport = ContactsDeclutterReport(
        duplicateClusters: [],
        incompleteContacts: []
    )
    public var contactsBackups: [ContactsBackupItem] = []
    public var hasScannedContacts: Bool = false
    private var demoContactRecords: [ContactRecord] = []

    // 5. Privacy EXIF / GPS Scrubber & Clipboard Tracking-URL Sanitizer
    public var lastMetadataSummary: MetadataInspectionSummary?
    public var scrubbedShareFileURL: URL?
    public var scrubbedFileLabel: String = ""
    public var lastClipboardSanitizeResult: ClipboardSanitizeResult?

    // 6. Scheduled Scan Reminders, Low-Storage Alerts, Cleanup History & Storage Trends
    public var scanReminderCadence: ScanReminderCadence = .off
    public var lowStorageThreshold: LowStorageAlertThreshold = .gb10
    public var cleanupEntries: [CleanupHistoryEntry] = []
    public var lifetimeReclaimedBytes: Int64 = 0
    public var cleanupLogShareURL: URL?
    public var isHistorySheetPresented: Bool = false
    public var trendSnapshots: [StorageTrendSnapshot] = []
    public var trendComparison: StorageTrendComparison?

    // Files & Downloads
    public var fileItems: [FileClutterItem] = []
    public var selectedFileIDs: Set<String> = []
    public var scannedFolderLabels: [String] = []
    public var fileFilter: FileFilterOption = .all

    // Storage & Protected Vault
    public var storageSnapshot: StorageSnapshot
    public var systemDataDiagnosis: SystemDataDiagnosis
    public var protectedEntries: [ProtectedEntry] = []

    public var activeCategoryDetail: DeclutterCategory?
    public var isVaultSheetPresented: Bool = false
    public var toastMessage: String?

    private let vaultStore: ProtectedVaultStore
    private let historyStore: CleanupHistoryStore
    private let trendStore: StorageTrendStore
    private let bookmarkDefaultsKey = "ClearMyiPhone.FolderBookmarks"

    public enum FileFilterOption: String, CaseIterable, Identifiable {
        case all = "All Clutter"
        case duplicates = "SHA-256 Duplicates"
        case oversizedImages = "Images > 4 MB"
        case large = "Large >= 25 MB"
        case stale = "Stale >= 60d"

        public var id: String { rawValue }

        public func localizedTitle(in locale: AppLocale) -> String {
            switch self {
            case .all: return AppLocalizer.string(.filterAllClutter, locale: locale)
            case .duplicates: return AppLocalizer.string(.filterDuplicates, locale: locale)
            case .oversizedImages: return AppLocalizer.string(.filterOversizedImages, locale: locale)
            case .large: return AppLocalizer.string(.filterLargeFiles, locale: locale)
            case .stale: return AppLocalizer.string(.filterStaleFiles, locale: locale)
            }
        }
    }

    public init() {
        self.vaultStore = ProtectedVaultStore()
        self.historyStore = CleanupHistoryStore()
        self.trendStore = StorageTrendStore()
        let initialStorage = StorageHealthMonitor.currentSnapshot()
        self.storageSnapshot = initialStorage
        self.systemDataDiagnosis = SystemDataExplainer.diagnose(snapshot: initialStorage)
        self.protectedEntries = vaultStore.entries
        self.photoAuthStatus = PhotoLibraryScanner.shared.authorizationStatus()
        self.contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
        self.scanReminderCadence = ScanScheduleManager.shared.savedCadence()
        self.lowStorageThreshold = ScanScheduleManager.shared.savedLowStorageThreshold()
        self.cleanupEntries = historyStore.entries
        self.lifetimeReclaimedBytes = historyStore.totalLifetimeBytesFreed
        self.trendSnapshots = trendStore.snapshots
        self.trendComparison = trendStore.latestComparison

        let args = CommandLine.arguments
        let envTab = ProcessInfo.processInfo.environment["CLEARMYIPHONE_DEMO_TAB"]
        var requestedTab: AppTab?
        var openSwipeOnLaunch = false
        var openOptimizerOnLaunch = false
        var openHistoryOnLaunch = false

        for arg in args {
            if arg == "--demo" {
                self.isDemoMode = true
            } else if arg.hasPrefix("--demo-tab=") {
                let raw = String(arg.dropFirst("--demo-tab=".count)).lowercased()
                if raw == "swipe" {
                    requestedTab = .declutter
                    openSwipeOnLaunch = true
                } else if raw == "optimizer" {
                    requestedTab = .declutter
                    openOptimizerOnLaunch = true
                } else if raw == "history" {
                    requestedTab = .health
                    openHistoryOnLaunch = true
                } else {
                    requestedTab = Self.parseTab(raw)
                }
                self.isDemoMode = true
            }
        }
        if let envTab, let parsed = Self.parseTab(envTab.lowercased()) {
            requestedTab = parsed
            self.isDemoMode = true
        }

        if let requestedTab {
            self.selectedTab = requestedTab
        }

        if isDemoMode {
            loadDemoDataset()
            if openSwipeOnLaunch {
                self.isSwipeSheetPresented = true
            } else if openOptimizerOnLaunch {
                self.isOptimizerSheetPresented = true
            } else if openHistoryOnLaunch {
                self.isHistorySheetPresented = true
            }
        } else {
            restoreBookmarkedFoldersAndScan()
            if photoAuthStatus == .authorized || photoAuthStatus == .limited {
                Task { await runSmartScan() }
            }
        }

        consumePendingShortcutRoute()
    }

    private static func parseTab(_ raw: String) -> AppTab? {
        switch raw {
        case "declutter", "smart", "home": return .declutter
        case "similar", "duplicates", "bursts": return .similar
        case "files", "downloads": return .files
        case "shield", "hygiene", "privacy": return .shield
        case "health", "storage": return .health
        default: return nil
        }
    }

    public func consumePendingShortcutRoute(_ explicitRaw: String? = nil) {
        let raw = explicitRaw ?? UserDefaults.standard.string(forKey: ShortcutRouteCommand.pendingDefaultsKey)
        guard let raw, let cmd = ShortcutRouteCommand(rawValue: raw) else { return }
        UserDefaults.standard.removeObject(forKey: ShortcutRouteCommand.pendingDefaultsKey)
        switch cmd {
        case .openSwipeDeclutter:
            selectedTab = .declutter
            isSwipeSheetPresented = true
        case .openVideoOptimizer:
            selectedTab = .declutter
            isOptimizerSheetPresented = true
        }
    }

    // MARK: - Computed Metrics

    public var totalReclaimableMediaBytes: Int64 {
        report.totalReclaimableBytes
    }

    public var selectedMediaBytes: Int64 {
        let lookup = report.allFlaggedCandidatesByID
        return selectedMediaIDs.reduce(Int64(0)) { sum, id in
            sum + (lookup[id]?.byteSize ?? 0)
        }
    }

    public var oversizedPhotoCandidates: [MediaCandidate] {
        ImageSqueezer.detectOversizedPhotos(
            in: rawCandidates,
            protectedIDs: vaultStore.protectedMediaIDs
        )
    }

    public var oversizedImageFileItems: [FileClutterItem] {
        fileItems.filter(\.isCompressibleImage)
    }

    public var estimatedOptimizerTotalSavingsBytes: Int64 {
        let videoSave = MediaOptimizerEngine.totalEstimatedVideoSavings(
            videos: report.largeVideos,
            preset: selectedCompressionPreset
        )
        let photoSave = ImageSqueezer.totalEstimatedPhotoSavings(
            photos: oversizedPhotoCandidates,
            preset: selectedPhotoSqueezePreset
        )
        let fileImageSave = ImageSqueezer.totalEstimatedImageFileSavings(
            files: fileItems,
            preset: selectedPhotoSqueezePreset
        )
        let liveSave = MediaOptimizerEngine.totalEstimatedLivePhotoSavings(
            livePhotos: report.livePhotos
        )
        return videoSave + photoSave + fileImageSave + liveSave
    }

    public var filteredFileItems: [FileClutterItem] {
        switch fileFilter {
        case .all:
            return fileItems
        case .duplicates:
            return fileItems.filter { $0.reasons.contains(.exactDuplicate) }
        case .oversizedImages:
            return fileItems.filter(\.isCompressibleImage)
        case .large:
            return fileItems.filter { $0.reasons.contains(.largeArchiveOrMedia) }
        case .stale:
            return fileItems.filter { $0.reasons.contains(.staleDownload) }
        }
    }

    public var totalFilesClutterBytes: Int64 {
        fileItems.reduce(0) { $0 + $1.byteSize }
    }

    public var selectedFilesBytes: Int64 {
        let byID = Dictionary(uniqueKeysWithValues: fileItems.map { ($0.id, $0) })
        return selectedFileIDs.reduce(Int64(0)) { sum, id in
            sum + (byID[id]?.byteSize ?? 0)
        }
    }

    public var combinedReclaimableBytes: Int64 {
        totalReclaimableMediaBytes + totalFilesClutterBytes
    }

    public var swipeMonthBuckets: [SwipeMonthBucket] {
        SwipeDeclutterEngine.monthBuckets(
            from: rawCandidates,
            protectedIDs: vaultStore.protectedMediaIDs
        )
    }

    public var lowStorageEvaluation: LowStorageAlertEvaluation {
        ScanScheduleEvaluator.evaluateLowStorage(
            freeBytes: storageSnapshot.availableImportantBytes,
            threshold: lowStorageThreshold,
            estimatedReclaimableBytes: combinedReclaimableBytes
        )
    }

    // MARK: - Demo & Live Scanning

    public func enableDemoMode() {
        isDemoMode = true
        loadDemoDataset()
        showToast("Demo Library loaded — removals & merges are simulated safely")
    }

    public func disableDemoMode() {
        isDemoMode = false
        rawCandidates = []
        fileItems = []
        selectedMediaIDs = []
        selectedFileIDs = []
        scannedFolderLabels = []
        hasCompletedInitialScan = false
        calendarSpamReport = CalendarSpamReport(suspiciousSubscribedCalendars: [], flaggedEvents: [])
        hasScannedCalendars = false
        contactsReport = ContactsDeclutterReport(duplicateClusters: [], incompleteContacts: [])
        hasScannedContacts = false
        lastMetadataSummary = nil
        lastClipboardSanitizeResult = nil
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        systemDataDiagnosis = SystemDataExplainer.diagnose(snapshot: storageSnapshot)
        photoAuthStatus = PhotoLibraryScanner.shared.authorizationStatus()
        scanReminderCadence = ScanScheduleManager.shared.savedCadence()
        lowStorageThreshold = ScanScheduleManager.shared.savedLowStorageThreshold()
        recomputeReport(resetSelection: true)
        restoreBookmarkedFoldersAndScan()
        if photoAuthStatus == .authorized || photoAuthStatus == .limited {
            Task { await runSmartScan() }
        }
    }

    public func loadDemoDataset() {
        storageSnapshot = DemoLibrary.storageSnapshot()
        systemDataDiagnosis = SystemDataExplainer.diagnose(
            snapshot: storageSnapshot,
            explicitSystemDataOverheadBytes: DemoLibrary.demoSystemDataOverheadBytes
        )
        rawCandidates = DemoLibrary.mediaCandidates()
        recomputeReport(resetSelection: true)

        let protectedPaths = vaultStore.protectedFilePaths
        fileItems = DemoLibrary.fileClutterItems().filter { !protectedPaths.contains($0.id) }
        selectedFileIDs = Set(fileItems.filter { $0.reasons.contains(.exactDuplicate) }.map(\.id))
        scannedFolderLabels = ["On My iPhone / Downloads", "On My iPhone / Documents"]

        calendarSpamReport = CalendarSpamScanner.analyze(
            calendars: DemoLibrary.calendarRecords(),
            events: DemoLibrary.calendarEvents()
        )
        hasScannedCalendars = true

        demoContactRecords = DemoLibrary.contactRecords()
        contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
        hasScannedContacts = true
        contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()

        lastMetadataSummary = DemoLibrary.sampleMetadataSummary()
        lastClipboardSanitizeResult = PrivacyHygieneEngine.sanitizeTrackingURLs(
            in: DemoLibrary.sampleDirtyClipboardURL()
        )

        scanReminderCadence = .weekly
        lowStorageThreshold = .gb20

        historyStore.replaceAllForDemo(DemoLibrary.cleanupHistoryEntries())
        syncCleanupHistoryState()

        trendStore.replaceAllForDemo(DemoLibrary.storageTrendSnapshots())
        trendSnapshots = trendStore.snapshots
        trendComparison = trendStore.latestComparison

        hasCompletedInitialScan = true
        scanProgress = 1.0
        scanStageText = "26 media findings · 4 burst clusters · 100% on-device"
    }

    public func runSmartScan() async {
        guard !isScanning else { return }

        if isDemoMode {
            isScanning = true
            scanProgress = 0.08
            scanStageText = "Computing 64-bit dHash perceptual fingerprints…"
            for step in 1...6 {
                try? await Task.sleep(for: .milliseconds(90))
                scanProgress = Double(step) / 6.0
                if step == 3 {
                    scanStageText = "Evaluating Laplacian edge sharpness & 4K bitrates…"
                } else if step == 5 {
                    scanStageText = "Ranking Best Shots & filtering Protected Vault…"
                }
            }
            loadDemoDataset()
            isScanning = false
            return
        }

        let status = await PhotoLibraryScanner.shared.requestAuthorization()
        photoAuthStatus = status
        guard status == .authorized || status == .limited else {
            scanStageText = "Grant Photo Library access or try Demo Library"
            return
        }

        isScanning = true
        scanProgress = 0.05
        scanStageText = "Preparing on-device PhotoKit scan…"
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        systemDataDiagnosis = SystemDataExplainer.diagnose(snapshot: storageSnapshot)

        let scanned = await PhotoLibraryScanner.shared.scanLocalLibrary { [weak self] progress, stage in
            Task { @MainActor in
                self?.scanProgress = max(0.05, progress)
                self?.scanStageText = stage
            }
        }

        rawCandidates = scanned
        recomputeReport(resetSelection: true)
        _ = trendStore.recordScanSnapshot(
            storage: storageSnapshot,
            report: report,
            filesBytes: totalFilesClutterBytes
        )
        trendSnapshots = trendStore.snapshots
        trendComparison = trendStore.latestComparison

        _ = await ScanScheduleManager.shared.evaluateAndNotifyIfLowStorage(
            snapshot: storageSnapshot,
            threshold: lowStorageThreshold,
            estimatedReclaimableBytes: combinedReclaimableBytes,
            isDemoMode: false
        )

        hasCompletedInitialScan = true
        isScanning = false
        scanProgress = 1.0
        scanStageText = "Analyzed \(scanned.count) items locally · Nothing uploaded"
    }

    private func recomputeReport(resetSelection: Bool) {
        let protectedIDs = vaultStore.protectedMediaIDs
        let nextReport = PhotoDeclutterEngine.analyze(
            candidates: rawCandidates,
            protectedIDs: protectedIDs
        )
        report = nextReport
        if resetSelection {
            selectedMediaIDs = nextReport.recommendedSelectedIDs
            swipeEngine = SwipeDeclutterEngine(candidates: rawCandidates, protectedIDs: protectedIDs)
        } else {
            let validIDs = Set(nextReport.allFlaggedCandidatesByID.keys)
            selectedMediaIDs = selectedMediaIDs.intersection(validIDs)
            swipeEngine.updateCandidates(rawCandidates, protectedIDs: protectedIDs)
        }
        protectedEntries = vaultStore.entries
    }

    // MARK: - Schedules, Cleanup History & Recovery

    public func updateReminderCadence(_ cadence: ScanReminderCadence) {
        scanReminderCadence = cadence
        Task {
            let ok = await ScanScheduleManager.shared.applyReminderCadence(cadence, isDemoMode: isDemoMode)
            if !ok && cadence != .off {
                scanReminderCadence = .off
                showToast("Enable Notifications in iOS Settings to schedule reminders")
            } else if cadence != .off {
                showToast("\(cadence.rawValue) local scan reminder scheduled")
            } else {
                showToast("Scheduled scan reminders turned off")
            }
        }
    }

    public func updateLowStorageThreshold(_ threshold: LowStorageAlertThreshold) {
        lowStorageThreshold = threshold
        ScanScheduleManager.shared.saveLowStorageThreshold(threshold)
        if threshold != .off {
            Task {
                _ = await ScanScheduleManager.shared.evaluateAndNotifyIfLowStorage(
                    snapshot: storageSnapshot,
                    threshold: threshold,
                    estimatedReclaimableBytes: combinedReclaimableBytes,
                    isDemoMode: isDemoMode
                )
            }
            showToast("Low-storage alert set to \(threshold.rawValue)")
        } else {
            showToast("Low-storage alert disabled")
        }
    }

    public func refreshCleanupLogExportFile() {
        cleanupLogShareURL = try? historyStore.writeExportLogFile()
    }

    public func restoreQuarantinedHistoryEntry(_ entry: CleanupHistoryEntry) {
        let count = historyStore.restoreQuarantinedEntry(id: entry.id)
        syncCleanupHistoryState()
        if isDemoMode {
            loadDemoDataset()
            // Mark restored on the demo history row so UI reflects it immediately
            _ = historyStore.restoreQuarantinedEntry(id: entry.id)
            syncCleanupHistoryState()
            showToast("Simulated restoring \(entry.itemCount) quarantined files")
        } else if count > 0 {
            restoreBookmarkedFoldersAndScan()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast("Restored \(count) quarantined files to their original folders")
        }
    }

    private func syncCleanupHistoryState() {
        cleanupEntries = historyStore.entries
        lifetimeReclaimedBytes = historyStore.totalLifetimeBytesFreed
        cleanupLogShareURL = try? historyStore.writeExportLogFile()
    }

    // MARK: - 1. Swipe Declutter Actions

    public func swipeStageCurrentForTrash() {
        guard swipeEngine.swipeLeftStageTrash() != nil else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    public func swipeKeepCurrent() {
        guard swipeEngine.swipeRightKeep() != nil else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    public func swipeUndoLast() {
        guard swipeEngine.undoLastDecision() != nil else { return }
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
    }

    public func setSwipeFilter(_ filter: SwipeDeckFilter) {
        swipeEngine.setFilter(filter)
    }

    public func commitSwipeStagedToTrash() async {
        let staged = swipeEngine.stagedTrashCandidates
        guard !staged.isEmpty else { return }
        let bytes = swipeEngine.stagedSavingsBytes
        let ids = staged.map(\.id)
        let titles = staged.map(\.title)

        if isDemoMode {
            _ = swipeEngine.markStagedCommitted()
            rawCandidates.removeAll { ids.contains($0.id) }
            recomputeReport(resetSelection: false)
            _ = historyStore.record(
                kind: .swipeDeclutter,
                itemCount: ids.count,
                bytesFreed: bytes,
                itemTitles: titles,
                recoveryStatus: .iosRecentlyDeleted(expiresAt: Date().addingTimeInterval(86_400 * 30))
            )
            syncCleanupHistoryState()
            showToast("Simulated moving \(ids.count) swiped items (\(ByteFormatting.string(fromByteCount: bytes))) to Recently Deleted")
            return
        }

        do {
            try await PhotoLibraryScanner.shared.moveAssetsToRecentlyDeleted(localIdentifiers: ids)
            _ = swipeEngine.markStagedCommitted()
            rawCandidates.removeAll { ids.contains($0.id) }
            recomputeReport(resetSelection: false)
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            _ = historyStore.record(
                kind: .swipeDeclutter,
                itemCount: ids.count,
                bytesFreed: bytes,
                itemTitles: titles,
                recoveryStatus: .iosRecentlyDeleted(expiresAt: Date().addingTimeInterval(86_400 * 30))
            )
            syncCleanupHistoryState()
            showToast("Moved \(ids.count) swiped items to iOS Recently Deleted (30-day recovery)")
        } catch {
            showToast("Trash commit cancelled")
        }
    }

    // MARK: - 2. Hardware HEVC Video Compressor & Live Photo -> Still Converter

    public func compressVideoCandidate(_ video: MediaCandidate) async {
        guard !isOptimizingMedia else { return }
        isOptimizingMedia = true
        optimizerProgressText = "Hardware HEVC encoding “\(video.title)”…"

        if isDemoMode {
            try? await Task.sleep(for: .milliseconds(350))
            let est = MediaOptimizerEngine.estimateVideoCompression(for: video, preset: selectedCompressionPreset)
            let outcome = MediaOptimizationOutcome(
                id: video.id,
                title: video.title,
                beforeBytes: est.beforeBytes,
                afterBytes: est.estimatedAfterBytes
            )
            completedOptimizations.insert(outcome, at: 0)
            if stageOriginalsForTrashAfterOptimize {
                rawCandidates.removeAll { $0.id == video.id }
                recomputeReport(resetSelection: false)
            }
            _ = historyStore.record(
                kind: .videoCompression,
                itemCount: 1,
                bytesFreed: outcome.savedBytes,
                itemTitles: ["\(video.title) (\(ByteFormatting.string(fromByteCount: outcome.beforeBytes)) → \(ByteFormatting.string(fromByteCount: outcome.afterBytes)))"],
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
            isOptimizingMedia = false
            optimizerProgressText = ""
            showToast("Simulated HEVC compression: saved \(ByteFormatting.string(fromByteCount: outcome.savedBytes)) (\(outcome.savingsPercent)%)")
            return
        }

        do {
            let outcome = try await MediaOptimizerService.shared.compressVideo(
                candidate: video,
                preset: selectedCompressionPreset
            )
            completedOptimizations.insert(outcome, at: 0)
            if stageOriginalsForTrashAfterOptimize {
                try? await PhotoLibraryScanner.shared.moveAssetsToRecentlyDeleted(localIdentifiers: [video.id])
                rawCandidates.removeAll { $0.id == video.id }
                recomputeReport(resetSelection: false)
            }
            _ = historyStore.record(
                kind: .videoCompression,
                itemCount: 1,
                bytesFreed: outcome.savedBytes,
                itemTitles: ["\(video.title) (\(ByteFormatting.string(fromByteCount: outcome.beforeBytes)) → \(ByteFormatting.string(fromByteCount: outcome.afterBytes)))"],
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast("Saved \(ByteFormatting.string(fromByteCount: outcome.savedBytes)) (\(outcome.savingsPercent)%) via HEVC")
        } catch {
            showToast(error.localizedDescription)
        }
        isOptimizingMedia = false
        optimizerProgressText = ""
    }

    public func batchConvertLivePhotosToStills(_ livePhotos: [MediaCandidate]) async {
        guard !livePhotos.isEmpty, !isOptimizingMedia else { return }
        isOptimizingMedia = true
        optimizerProgressText = "Extracting full-resolution stills from \(livePhotos.count) Live Photos…"

        if isDemoMode {
            try? await Task.sleep(for: .milliseconds(350))
            var totalSaved: Int64 = 0
            for item in livePhotos {
                let est = MediaOptimizerEngine.estimateLivePhotoStillConversion(for: item)
                let outcome = MediaOptimizationOutcome(
                    id: item.id,
                    title: item.title,
                    beforeBytes: est.beforeBytes,
                    afterBytes: est.estimatedAfterBytes
                )
                totalSaved += outcome.savedBytes
                completedOptimizations.insert(outcome, at: 0)
            }
            if stageOriginalsForTrashAfterOptimize {
                let ids = Set(livePhotos.map(\.id))
                rawCandidates.removeAll { ids.contains($0.id) }
                recomputeReport(resetSelection: false)
            }
            _ = historyStore.record(
                kind: .livePhotoStillConversion,
                itemCount: livePhotos.count,
                bytesFreed: totalSaved,
                itemTitles: livePhotos.map(\.title),
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
            isOptimizingMedia = false
            optimizerProgressText = ""
            showToast("Simulated converting \(livePhotos.count) Live Photos -> Stills (saved \(ByteFormatting.string(fromByteCount: totalSaved)))")
            return
        }

        var convertedIDs: [String] = []
        var convertedTitles: [String] = []
        var totalSaved: Int64 = 0
        for item in livePhotos {
            if let outcome = try? await MediaOptimizerService.shared.extractStillFromLivePhoto(candidate: item) {
                completedOptimizations.insert(outcome, at: 0)
                convertedIDs.append(item.id)
                convertedTitles.append(item.title)
                totalSaved += outcome.savedBytes
            }
        }
        if stageOriginalsForTrashAfterOptimize && !convertedIDs.isEmpty {
            try? await PhotoLibraryScanner.shared.moveAssetsToRecentlyDeleted(localIdentifiers: convertedIDs)
            let idSet = Set(convertedIDs)
            rawCandidates.removeAll { idSet.contains($0.id) }
            recomputeReport(resetSelection: false)
        }
        if !convertedIDs.isEmpty {
            _ = historyStore.record(
                kind: .livePhotoStillConversion,
                itemCount: convertedIDs.count,
                bytesFreed: totalSaved,
                itemTitles: convertedTitles,
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
        }
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        isOptimizingMedia = false
        optimizerProgressText = ""
        showToast("Extracted \(convertedIDs.count) crisp stills · Saved \(ByteFormatting.string(fromByteCount: totalSaved))")
    }

    public func squeezePhotoCandidate(_ photo: MediaCandidate) async {
        await batchSqueezePhotos([photo])
    }

    public func batchSqueezePhotos(_ photos: [MediaCandidate]) async {
        guard !photos.isEmpty, !isOptimizingMedia else { return }
        isOptimizingMedia = true
        optimizerProgressText = "ImageIO squeezing \(photos.count) oversized photo\(photos.count == 1 ? "" : "s")…"

        if isDemoMode {
            try? await Task.sleep(for: .milliseconds(320))
            var totalSaved: Int64 = 0
            var titles: [String] = []
            for item in photos {
                let est = ImageSqueezer.estimatePhotoSqueeze(for: item, preset: selectedPhotoSqueezePreset)
                let outcome = MediaOptimizationOutcome(
                    id: item.id,
                    title: item.title,
                    beforeBytes: est.beforeBytes,
                    afterBytes: est.estimatedAfterBytes
                )
                totalSaved += outcome.savedBytes
                titles.append("\(item.title) (\(ByteFormatting.string(fromByteCount: outcome.beforeBytes)) → \(ByteFormatting.string(fromByteCount: outcome.afterBytes)))")
                completedOptimizations.insert(outcome, at: 0)
            }
            if stageOriginalsForTrashAfterOptimize {
                let ids = Set(photos.map(\.id))
                rawCandidates.removeAll { ids.contains($0.id) }
                selectedMediaIDs.subtract(ids)
                recomputeReport(resetSelection: false)
            }
            _ = historyStore.record(
                kind: .photoSqueeze,
                itemCount: photos.count,
                bytesFreed: totalSaved,
                itemTitles: titles,
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
            isOptimizingMedia = false
            optimizerProgressText = ""
            showToast("Simulated ImageIO squeeze: saved \(ByteFormatting.string(fromByteCount: totalSaved)) across \(photos.count) photo\(photos.count == 1 ? "" : "s")")
            return
        }

        var squeezedIDs: [String] = []
        var squeezedTitles: [String] = []
        var totalSaved: Int64 = 0
        for item in photos {
            if let outcome = try? await MediaOptimizerService.shared.squeezePhoto(
                candidate: item,
                preset: selectedPhotoSqueezePreset
            ) {
                completedOptimizations.insert(outcome, at: 0)
                squeezedIDs.append(item.id)
                squeezedTitles.append("\(item.title) (\(ByteFormatting.string(fromByteCount: outcome.beforeBytes)) → \(ByteFormatting.string(fromByteCount: outcome.afterBytes)))")
                totalSaved += outcome.savedBytes
            }
        }

        if stageOriginalsForTrashAfterOptimize && !squeezedIDs.isEmpty {
            try? await PhotoLibraryScanner.shared.moveAssetsToRecentlyDeleted(localIdentifiers: squeezedIDs)
            let idSet = Set(squeezedIDs)
            rawCandidates.removeAll { idSet.contains($0.id) }
            selectedMediaIDs.subtract(idSet)
            recomputeReport(resetSelection: false)
        }

        if !squeezedIDs.isEmpty {
            _ = historyStore.record(
                kind: .photoSqueeze,
                itemCount: squeezedIDs.count,
                bytesFreed: totalSaved,
                itemTitles: squeezedTitles,
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast("Squeezed \(squeezedIDs.count) photo\(squeezedIDs.count == 1 ? "" : "s") · Saved \(ByteFormatting.string(fromByteCount: totalSaved))")
        } else {
            showToast("Photos are already tightly compressed")
        }
        isOptimizingMedia = false
        optimizerProgressText = ""
    }

    public func squeezeFileClutterImage(_ item: FileClutterItem) {
        if isDemoMode {
            let est = ImageSqueezer.estimateFileSqueeze(for: item, preset: selectedPhotoSqueezePreset)
            let outcome = MediaOptimizationOutcome(
                id: item.id,
                title: item.fileName,
                beforeBytes: est.beforeBytes,
                afterBytes: est.estimatedAfterBytes
            )
            completedOptimizations.insert(outcome, at: 0)
            fileItems.removeAll { $0.id == item.id }
            selectedFileIDs.remove(item.id)
            _ = historyStore.record(
                kind: .photoSqueeze,
                itemCount: 1,
                bytesFreed: outcome.savedBytes,
                itemTitles: ["\(item.relativePath) (\(ByteFormatting.string(fromByteCount: outcome.beforeBytes)) → \(ByteFormatting.string(fromByteCount: outcome.afterBytes)))"],
                recoveryStatus: .demoSimulated
            )
            syncCleanupHistoryState()
            showToast("Simulated squeezing \(item.fileName): saved \(ByteFormatting.string(fromByteCount: outcome.savedBytes)) (\(outcome.savingsPercent)%)")
            return
        }

        squeezePickedImageFile(item.url, matchedFileItemID: item.id)
    }

    public func squeezePickedImageFile(_ url: URL, matchedFileItemID: String? = nil) {
        let hasScope = url.startAccessingSecurityScopedResource()
        defer { if hasScope { url.stopAccessingSecurityScopedResource() } }

        do {
            let (result, outputURL, _) = try ImageSqueezer.squeezeImageFile(
                at: url,
                preset: selectedPhotoSqueezePreset,
                historyStore: stageOriginalsForTrashAfterOptimize ? historyStore : nil
            )
            let outcome = MediaOptimizationOutcome(
                id: matchedFileItemID ?? outputURL.path,
                title: outputURL.lastPathComponent,
                beforeBytes: result.beforeBytes,
                afterBytes: result.afterBytes
            )
            completedOptimizations.insert(outcome, at: 0)
            if let matchedFileItemID {
                fileItems.removeAll { $0.id == matchedFileItemID }
                selectedFileIDs.remove(matchedFileItemID)
            }
            if !stageOriginalsForTrashAfterOptimize {
                _ = historyStore.record(
                    kind: .photoSqueeze,
                    itemCount: 1,
                    bytesFreed: result.savedBytes,
                    itemTitles: ["\(url.lastPathComponent) → \(outputURL.lastPathComponent)"],
                    recoveryStatus: .optimizedCopySaved
                )
            }
            syncCleanupHistoryState()
            restoreBookmarkedFoldersAndScan()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast("Squeezed \(url.lastPathComponent): saved \(ByteFormatting.string(fromByteCount: result.savedBytes)) (\(result.savingsPercent)%)")
        } catch {
            showToast(error.localizedDescription)
        }
    }

    // MARK: - 3. Calendar Spam Shield Actions

    public func scanCalendarSpam() async {
        if isDemoMode {
            calendarSpamReport = CalendarSpamScanner.analyze(
                calendars: DemoLibrary.calendarRecords(),
                events: DemoLibrary.calendarEvents()
            )
            hasScannedCalendars = true
            showToast("Scanned calendars locally — \(calendarSpamReport.flaggedEvents.count) spam threats detected")
            return
        }

        let granted = await CalendarSpamService.shared.requestFullAccess()
        guard granted else {
            showToast("Grant Calendar access in Settings to scan for spam invitations")
            return
        }
        calendarSpamReport = CalendarSpamService.shared.scanLocalCalendars()
        hasScannedCalendars = true
        showToast("Calendar scan complete · \(calendarSpamReport.totalThreatCount) spam findings")
    }

    public func purgeRemovableSpamEvents() {
        let removableIDs = calendarSpamReport.removableEvents.map(\.id)
        guard !removableIDs.isEmpty else { return }

        if isDemoMode {
            let remaining = calendarSpamReport.readOnlySubscriptionEvents
            calendarSpamReport = CalendarSpamReport(
                suspiciousSubscribedCalendars: calendarSpamReport.suspiciousSubscribedCalendars,
                flaggedEvents: remaining
            )
            showToast("Simulated removing \(removableIDs.count) spam calendar series")
            return
        }

        do {
            let count = try CalendarSpamService.shared.removeSpamEvents(identifiers: removableIDs)
            calendarSpamReport = CalendarSpamService.shared.scanLocalCalendars()
            showToast("Removed \(count) spam calendar events")
        } catch {
            showToast("Failed to remove spam events: \(error.localizedDescription)")
        }
    }

    // MARK: - 4. Smart Contacts Declutter & Mandatory .vcf Backup Actions

    public func scanContacts() async {
        if isDemoMode {
            demoContactRecords = DemoLibrary.contactRecords()
            contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
            hasScannedContacts = true
            showToast("Found \(contactsReport.duplicateClusters.count) duplicate groups & \(contactsReport.incompleteContacts.count) incomplete shells")
            return
        }

        let granted = await ContactsDeclutterService.shared.requestAccess()
        guard granted else {
            showToast("Grant Contacts access in Settings to detect duplicates")
            return
        }
        if let report = try? ContactsDeclutterService.shared.scanLocalContacts() {
            contactsReport = report
            hasScannedContacts = true
            contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
        }
    }

    public func backupAndMergeAllDuplicateContacts() {
        let clusters = contactsReport.duplicateClusters
        guard !clusters.isEmpty else { return }

        if isDemoMode {
            let vcardData = ContactsDeclutterEngine.serializeVCardSnapshot(contacts: demoContactRecords)
            if let snap = try? ContactsDeclutterService.shared.backupVault.saveSnapshot(
                vcardData: vcardData,
                contactCount: demoContactRecords.count
            ) {
                contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
                let redundantIDs = Set(clusters.flatMap { $0.mergedPreview.redundantContactIDs })
                demoContactRecords.removeAll { redundantIDs.contains($0.id) }
                contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
                showToast("Saved \(snap.fileName) & simulated merging \(clusters.count) duplicate groups")
            }
            return
        }

        do {
            let snap = try ContactsDeclutterService.shared.backupAndMerge(clusters: clusters)
            contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
            contactsReport = (try? ContactsDeclutterService.shared.scanLocalContacts())
                ?? ContactsDeclutterReport(duplicateClusters: [], incompleteContacts: [])
            showToast("Backed up (\(snap.contactCount) contacts) & merged \(clusters.count) duplicate groups")
        } catch {
            showToast(error.localizedDescription)
        }
    }

    public func backupAndRemoveIncompleteContacts() {
        let ids = contactsReport.incompleteContacts.map(\.id)
        guard !ids.isEmpty else { return }

        if isDemoMode {
            let vcardData = ContactsDeclutterEngine.serializeVCardSnapshot(contacts: demoContactRecords)
            if (try? ContactsDeclutterService.shared.backupVault.saveSnapshot(
                vcardData: vcardData,
                contactCount: demoContactRecords.count
            )) != nil {
                contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
                let idSet = Set(ids)
                demoContactRecords.removeAll { idSet.contains($0.id) }
                contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
                showToast("Backed up .vcf & simulated removing \(ids.count) incomplete contacts")
            }
            return
        }

        do {
            _ = try ContactsDeclutterService.shared.backupAndDeleteIncomplete(contactIDs: ids)
            contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
            contactsReport = (try? ContactsDeclutterService.shared.scanLocalContacts())
                ?? ContactsDeclutterReport(duplicateClusters: [], incompleteContacts: [])
            showToast("Backed up .vcf & removed \(ids.count) incomplete contacts")
        } catch {
            showToast(error.localizedDescription)
        }
    }

    public func restoreContactsBackup(_ item: ContactsBackupItem) {
        if isDemoMode {
            loadDemoDataset()
            showToast("Simulated restoring \(item.contactCount) contacts from \(item.fileName)")
            return
        }
        do {
            let count = try ContactsDeclutterService.shared.restoreContacts(from: item)
            contactsReport = (try? ContactsDeclutterService.shared.scanLocalContacts()) ?? contactsReport
            showToast("Restored \(count) contacts from .vcf snapshot")
        } catch {
            showToast("Restore failed: \(error.localizedDescription)")
        }
    }

    // MARK: - 5. Privacy EXIF / GPS Scrubber & Clipboard Sanitizer

    public func scrubPickedImageData(_ data: Data, suggestedName: String = "CleanPhoto.jpg") {
        lastMetadataSummary = PrivacyHygieneEngine.inspectImageMetadata(data: data)
        do {
            let cleanBytes = try PrivacyHygieneEngine.scrubImageMetadata(data: data)
            let outURL = FileManager.default.temporaryDirectory.appendingPathComponent("Scrubbed-\(suggestedName)")
            try cleanBytes.write(to: outURL, options: [.atomic])
            scrubbedShareFileURL = outURL
            scrubbedFileLabel = outURL.lastPathComponent
            showToast("Stripped GPS, EXIF & MakerApple metadata locally")
        } catch {
            showToast(error.localizedDescription)
        }
    }

    public func scrubPickedPDFFile(_ url: URL) {
        let hasScope = url.startAccessingSecurityScopedResource()
        defer { if hasScope { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url),
              let cleanData = try? PrivacyHygieneEngine.scrubPDFMetadata(data: data)
        else {
            showToast("Could not scrub PDF metadata")
            return
        }
        let outURL = FileManager.default.temporaryDirectory.appendingPathComponent("Scrubbed-\(url.lastPathComponent)")
        try? cleanData.write(to: outURL, options: [.atomic])
        scrubbedShareFileURL = outURL
        scrubbedFileLabel = outURL.lastPathComponent
        showToast("Stripped PDF Author, Creator & Producer metadata")
    }

    public func sanitizeClipboardTrackingLinks() {
        let current = UIPasteboard.general.string ?? (isDemoMode ? DemoLibrary.sampleDirtyClipboardURL() : "")
        guard !current.isEmpty else {
            showToast("Clipboard is empty — copy a link first")
            return
        }
        let result = PrivacyHygieneEngine.sanitizeTrackingURLs(in: current)
        lastClipboardSanitizeResult = result
        if result.didModify {
            UIPasteboard.general.string = result.cleanedText
            showToast("Stripped \(result.removedParameters.count) tracking tags from clipboard link")
        } else {
            showToast("Link is already clean — zero tracking parameters found")
        }
    }

    public func wipeClipboard() {
        UIPasteboard.general.items = []
        lastClipboardSanitizeResult = nil
        showToast("Clipboard wiped clean")
    }

    // MARK: - Selection & Protected Vault

    public func toggleMediaSelection(_ id: String) {
        if selectedMediaIDs.contains(id) {
            selectedMediaIDs.remove(id)
        } else {
            selectedMediaIDs.insert(id)
        }
    }

    public func toggleCategorySelection(_ category: DeclutterCategory) {
        let ids = Set(report.candidates(for: category).map(\.id))
        guard !ids.isEmpty else { return }
        if ids.isSubset(of: selectedMediaIDs) {
            selectedMediaIDs.subtract(ids)
        } else {
            selectedMediaIDs.formUnion(ids)
        }
    }

    public func selectedCount(in category: DeclutterCategory) -> Int {
        report.candidates(for: category).filter { selectedMediaIDs.contains($0.id) }.count
    }

    public func toggleFileSelection(_ id: String) {
        if selectedFileIDs.contains(id) {
            selectedFileIDs.remove(id)
        } else {
            selectedFileIDs.insert(id)
        }
    }

    public func protectMedia(_ candidate: MediaCandidate) {
        vaultStore.protectMedia(candidate)
        selectedMediaIDs.remove(candidate.id)
        recomputeReport(resetSelection: false)
        showToast("Protected “\(candidate.title)” in Vault")
    }

    public func protectFile(_ item: FileClutterItem) {
        vaultStore.protectFile(item)
        selectedFileIDs.remove(item.id)
        fileItems.removeAll { $0.id == item.id }
        protectedEntries = vaultStore.entries
        showToast("Protected “\(item.fileName)” in Vault")
    }

    public func unprotect(id: String) {
        vaultStore.unprotect(id: id)
        protectedEntries = vaultStore.entries
        if isDemoMode {
            loadDemoDataset()
        } else {
            recomputeReport(resetSelection: false)
            restoreBookmarkedFoldersAndScan()
        }
    }

    // MARK: - Safe Cleanup Actions

    public func moveSelectedMediaToRecentlyDeleted() async {
        let idsToDelete = Array(selectedMediaIDs)
        guard !idsToDelete.isEmpty else { return }
        let reclaimed = selectedMediaBytes
        let lookup = report.allFlaggedCandidatesByID
        let titles = idsToDelete.compactMap { lookup[$0]?.title }

        if isDemoMode {
            rawCandidates.removeAll { selectedMediaIDs.contains($0.id) }
            selectedMediaIDs.removeAll()
            recomputeReport(resetSelection: false)
            _ = historyStore.record(
                kind: .photoDeclutter,
                itemCount: idsToDelete.count,
                bytesFreed: reclaimed,
                itemTitles: titles,
                recoveryStatus: .iosRecentlyDeleted(expiresAt: Date().addingTimeInterval(86_400 * 30))
            )
            syncCleanupHistoryState()
            showToast("Simulated moving \(idsToDelete.count) items (\(ByteFormatting.string(fromByteCount: reclaimed))) to Recently Deleted")
            return
        }

        do {
            try await PhotoLibraryScanner.shared.moveAssetsToRecentlyDeleted(localIdentifiers: idsToDelete)
            rawCandidates.removeAll { selectedMediaIDs.contains($0.id) }
            selectedMediaIDs.removeAll()
            recomputeReport(resetSelection: false)
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            _ = historyStore.record(
                kind: .photoDeclutter,
                itemCount: idsToDelete.count,
                bytesFreed: reclaimed,
                itemTitles: titles,
                recoveryStatus: .iosRecentlyDeleted(expiresAt: Date().addingTimeInterval(86_400 * 30))
            )
            syncCleanupHistoryState()
            showToast("Moved \(idsToDelete.count) items to iOS Recently Deleted (30-day recovery)")
        } catch {
            showToast("Cleanup cancelled or declined")
        }
    }

    public func removeSelectedFiles() {
        guard !selectedFileIDs.isEmpty else { return }
        let targetItems = fileItems.filter { selectedFileIDs.contains($0.id) }
        let bytes = selectedFilesBytes

        if isDemoMode {
            fileItems.removeAll { selectedFileIDs.contains($0.id) }
            selectedFileIDs.removeAll()
            _ = historyStore.record(
                kind: .filesCleanup,
                itemCount: targetItems.count,
                bytesFreed: bytes,
                itemTitles: targetItems.map(\.relativePath),
                recoveryStatus: .demoSimulated
            )
            syncCleanupHistoryState()
            showToast("Simulated quarantining \(targetItems.count) files (\(ByteFormatting.string(fromByteCount: bytes)))")
            return
        }

        var activeScopes: [URL] = []
        for item in targetItems where item.url.startAccessingSecurityScopedResource() {
            activeScopes.append(item.url)
        }
        defer {
            for url in activeScopes {
                url.stopAccessingSecurityScopedResource()
            }
        }

        if let entry = historyStore.quarantineAndRecordFiles(targetItems) {
            let removedPaths = Set(targetItems.map(\.id))
            fileItems.removeAll { removedPaths.contains($0.id) }
            selectedFileIDs.subtract(removedPaths)
            syncCleanupHistoryState()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast("Quarantined \(entry.itemCount) files (\(ByteFormatting.string(fromByteCount: entry.bytesFreed))) · 1-tap restorable")
        }
    }

    // MARK: - Security-Scoped Folder Scanning (`On My iPhone` / `Downloads`)

    public func handlePickedFolder(_ folderURL: URL) {
        if isDemoMode {
            isDemoMode = false
        }
        let hasScope = folderURL.startAccessingSecurityScopedResource()
        defer { if hasScope { folderURL.stopAccessingSecurityScopedResource() } }

        saveFolderBookmark(folderURL)
        scanFolders([folderURL])
    }

    private func saveFolderBookmark(_ url: URL) {
        guard let bookmark = try? url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil) else {
            return
        }
        var existing = (UserDefaults.standard.array(forKey: bookmarkDefaultsKey) as? [Data]) ?? []
        existing.append(bookmark)
        if existing.count > 6 {
            existing = Array(existing.suffix(6))
        }
        UserDefaults.standard.set(existing, forKey: bookmarkDefaultsKey)
    }

    private func restoreBookmarkedFoldersAndScan() {
        guard let bookmarks = UserDefaults.standard.array(forKey: bookmarkDefaultsKey) as? [Data],
              !bookmarks.isEmpty
        else { return }

        var urls: [URL] = []
        for data in bookmarks {
            var stale = false
            if let url = try? URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale) {
                urls.append(url)
            }
        }
        if !urls.isEmpty {
            scanFolders(urls)
        }
    }

    private func scanFolders(_ urls: [URL]) {
        var activeScopes: [URL] = []
        for url in urls where url.startAccessingSecurityScopedResource() {
            activeScopes.append(url)
        }
        defer {
            for url in activeScopes {
                url.stopAccessingSecurityScopedResource()
            }
        }

        if let scanned = try? FilesScanner.scan(roots: urls, protectedPaths: vaultStore.protectedFilePaths) {
            fileItems = scanned
            selectedFileIDs = Set(scanned.filter { $0.reasons.contains(.exactDuplicate) }.map(\.id))
            scannedFolderLabels = Array(Set(urls.map(\.lastPathComponent))).sorted()
        }
    }

    private func showToast(_ text: String) {
        toastMessage = text
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3.2))
            if self.toastMessage == text {
                self.toastMessage = nil
            }
        }
    }
}
