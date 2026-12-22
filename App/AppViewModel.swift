import Combine
import Foundation
import Observation
import Photos
import SwiftUI
import UIKit
import ClearMyiPhoneCore

@MainActor
@Observable
public final class AppViewModel {
    public enum ScanStageState: Sendable, Equatable {
        case idleComplete
        case demoSummary(findings: Int, clusters: Int)
        case computingDHash
        case evaluatingSharpness
        case rankingBestShots
        case needPermission
        case preparingPhotoKit
        case analyzingProgress(current: Int, total: Int)
        case analyzedTotal(count: Int)
        case analyzedNewest(count: Int, total: Int)

        public func localizedText(in locale: AppLocale) -> String {
            switch self {
            case .idleComplete:
                return AppLocalizer.string(.scanStageIdleComplete, locale: locale)
            case .demoSummary(let findings, let clusters):
                return AppLocalizer.format(.scanStageDemoSummary, locale: locale, findings, clusters)
            case .computingDHash:
                return AppLocalizer.string(.scanStageComputingDHash, locale: locale)
            case .evaluatingSharpness:
                return AppLocalizer.string(.scanStageEvaluatingSharpness, locale: locale)
            case .rankingBestShots:
                return AppLocalizer.string(.scanStageRankingBestShots, locale: locale)
            case .needPermission:
                return AppLocalizer.string(.scanStageNeedPermission, locale: locale)
            case .preparingPhotoKit:
                return AppLocalizer.string(.scanStagePreparingPhotoKit, locale: locale)
            case .analyzingProgress(let current, let total):
                return AppLocalizer.format(.scanStageAnalyzingProgress, locale: locale, current, total)
            case .analyzedTotal(let count):
                return AppLocalizer.format(.scanStageAnalyzedTotal, locale: locale, count)
            case .analyzedNewest(let count, let total):
                return AppLocalizer.format(.scanStageAnalyzedNewest, locale: locale, count, total)
            }
        }
    }

    public var selectedTab: AppTab = .declutter
    public var isDemoMode: Bool = false
    public var isScanning: Bool = false
    public var scanProgress: Double = 1.0
    public var scanStageState: ScanStageState = .idleComplete
    public var scanStageText: String = ""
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
    /// Sample backups go to a temporary folder so they never sit next to real ones, where restoring them would
    /// add made-up people to the address book.
    private let demoContactsVault = ContactsBackupVault(
        directoryURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhone-DemoContactsBackups", isDirectory: true)
    )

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
    public var quarantinedBytes: Int64 = 0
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
    public var systemDataComponents: [SystemDataComponent]
    public var protectedEntries: [ProtectedEntry] = []

    public var activeCategoryDetail: DeclutterCategory?
    public var isVaultSheetPresented: Bool = false
    public var toastMessage: String?

    private let vaultStore: ProtectedVaultStore
    private let historyStore: CleanupHistoryStore
    private let trendStore: StorageTrendStore
    private let bookmarkDefaultsKey = "ClearMyiPhone.FolderBookmarks"
    @ObservationIgnored private var localeCancellable: AnyCancellable?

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

    private var activeLocale: AppLocale {
        AppLocalizer.shared.resolvedLocale
    }

    public init() {
        let initialLocale = AppLocalizer.shared.resolvedLocale
        self.vaultStore = ProtectedVaultStore()
        self.historyStore = CleanupHistoryStore()
        self.trendStore = StorageTrendStore()
        let initialStorage = StorageHealthMonitor.currentSnapshot()
        self.storageSnapshot = initialStorage
        self.systemDataDiagnosis = SystemDataExplainer.diagnose(snapshot: initialStorage, locale: initialLocale)
        self.systemDataComponents = SystemDataExplainer.components(in: initialLocale)
        self.scanStageText = ScanStageState.idleComplete.localizedText(in: initialLocale)
        self.protectedEntries = vaultStore.entries
        self.photoAuthStatus = PhotoLibraryScanner.shared.authorizationStatus()
        self.contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
        self.scanReminderCadence = ScanScheduleManager.shared.savedCadence()
        self.lowStorageThreshold = ScanScheduleManager.shared.savedLowStorageThreshold()
        self.cleanupEntries = historyStore.entries
        self.lifetimeReclaimedBytes = historyStore.totalLifetimeBytesFreed
        self.quarantinedBytes = historyStore.quarantinedBytes
        self.trendSnapshots = trendStore.snapshots
        self.trendComparison = trendStore.latestComparison

        self.localeCancellable = AppLocalizer.shared.$locale
            .receive(on: RunLoop.main)
            .sink { [weak self] newLocale in
                self?.refreshForLocale(newLocale)
            }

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

    /// Immediately refreshes localized model diagnoses, System Data buckets, scan stage text, demo folder labels,
    /// and exported audit log whenever the user switches language in Settings / Health.
    public func refreshForLocale(_ locale: AppLocale) {
        systemDataComponents = SystemDataExplainer.components(in: locale)
        systemDataDiagnosis = SystemDataExplainer.diagnose(
            snapshot: storageSnapshot,
            explicitSystemDataOverheadBytes: isDemoMode ? DemoLibrary.demoSystemDataOverheadBytes : nil,
            locale: locale
        )
        scanStageText = scanStageState.localizedText(in: locale)
        if isDemoMode {
            scannedFolderLabels = [
                AppLocalizer.string(.demoFolderDownloadsLabel, locale: locale),
                AppLocalizer.string(.demoFolderDocumentsLabel, locale: locale)
            ]
        }
        if cleanupLogShareURL != nil || isHistorySheetPresented {
            cleanupLogShareURL = try? historyStore.writeExportLogFile(locale: locale)
        }
    }

    private func setScanStage(_ state: ScanStageState) {
        scanStageState = state
        scanStageText = state.localizedText(in: activeLocale)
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

    public func swipeMonthBuckets(in locale: AppLocale) -> [SwipeMonthBucket] {
        SwipeDeclutterEngine.monthBuckets(
            from: rawCandidates,
            protectedIDs: vaultStore.protectedMediaIDs,
            locale: locale
        )
    }

    public var swipeMonthBuckets: [SwipeMonthBucket] {
        swipeMonthBuckets(in: activeLocale)
    }

    public var lowStorageEvaluation: LowStorageAlertEvaluation {
        ScanScheduleEvaluator.evaluateLowStorage(
            freeBytes: storageSnapshot.availableImportantBytes,
            threshold: lowStorageThreshold,
            estimatedReclaimableBytes: combinedReclaimableBytes,
            locale: activeLocale
        )
    }

    // MARK: - Demo & Live Scanning

    public func enableDemoMode() {
        isDemoMode = true
        loadDemoDataset()
        showToast(AppLocalizer.shared.t(.toastDemoLoaded))
    }

    public func disableDemoMode() {
        isDemoMode = false
        historyStore.endDemo()
        trendStore.endDemo()
        syncCleanupHistoryState()
        trendSnapshots = trendStore.snapshots
        trendComparison = trendStore.latestComparison
        completedOptimizations = []
        demoContactRecords = []
        contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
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
        systemDataDiagnosis = SystemDataExplainer.diagnose(snapshot: storageSnapshot, locale: activeLocale)
        systemDataComponents = SystemDataExplainer.components(in: activeLocale)
        photoAuthStatus = PhotoLibraryScanner.shared.authorizationStatus()
        scanReminderCadence = ScanScheduleManager.shared.savedCadence()
        lowStorageThreshold = ScanScheduleManager.shared.savedLowStorageThreshold()
        setScanStage(.idleComplete)
        recomputeReport(resetSelection: true)
        restoreBookmarkedFoldersAndScan()
        if photoAuthStatus == .authorized || photoAuthStatus == .limited {
            Task { await runSmartScan() }
        }
    }

    public func loadDemoDataset() {
        let loc = activeLocale
        storageSnapshot = DemoLibrary.storageSnapshot()
        systemDataComponents = SystemDataExplainer.components(in: loc)
        systemDataDiagnosis = SystemDataExplainer.diagnose(
            snapshot: storageSnapshot,
            explicitSystemDataOverheadBytes: DemoLibrary.demoSystemDataOverheadBytes,
            locale: loc
        )
        rawCandidates = DemoLibrary.mediaCandidates()
        recomputeReport(resetSelection: true)

        let protectedPaths = vaultStore.protectedFilePaths
        fileItems = DemoLibrary.fileClutterItems().filter { !protectedPaths.contains($0.id) }
        selectedFileIDs = Set(fileItems.filter { $0.reasons.contains(.exactDuplicate) }.map(\.id))
        scannedFolderLabels = [
            AppLocalizer.string(.demoFolderDownloadsLabel, locale: loc),
            AppLocalizer.string(.demoFolderDocumentsLabel, locale: loc)
        ]

        calendarSpamReport = CalendarSpamScanner.analyze(
            calendars: DemoLibrary.calendarRecords(),
            events: DemoLibrary.calendarEvents()
        )
        hasScannedCalendars = true

        demoContactRecords = DemoLibrary.contactRecords()
        contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
        hasScannedContacts = true
        contactsBackups = demoContactsVault.listBackups()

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
        setScanStage(.demoSummary(findings: report.allFlaggedCandidatesByID.count, clusters: report.clusters.count))
    }

    public func runSmartScan() async {
        guard !isScanning else { return }

        if isDemoMode {
            isScanning = true
            scanProgress = 0.08
            setScanStage(.computingDHash)
            for step in 1...6 {
                try? await Task.sleep(for: .milliseconds(90))
                scanProgress = Double(step) / 6.0
                if step == 3 {
                    setScanStage(.evaluatingSharpness)
                } else if step == 5 {
                    setScanStage(.rankingBestShots)
                }
            }
            loadDemoDataset()
            isScanning = false
            return
        }

        let status = await PhotoLibraryScanner.shared.requestAuthorization()
        photoAuthStatus = status
        guard status == .authorized || status == .limited else {
            setScanStage(.needPermission)
            return
        }

        isScanning = true
        scanProgress = 0.05
        setScanStage(.preparingPhotoKit)
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        systemDataDiagnosis = SystemDataExplainer.diagnose(snapshot: storageSnapshot, locale: activeLocale)

        let scanned = await PhotoLibraryScanner.shared.scanLocalLibrary { [weak self] progress, current, total in
            Task { @MainActor in
                self?.scanProgress = max(0.05, progress)
                self?.setScanStage(.analyzingProgress(current: current, total: total))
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
        let libraryCount = PhotoLibraryScanner.shared.libraryAssetCount()
        if libraryCount > scanned.count {
            setScanStage(.analyzedNewest(count: scanned.count, total: libraryCount))
        } else {
            setScanStage(.analyzedTotal(count: scanned.count))
        }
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
            let loc = activeLocale
            if !ok && cadence != .off {
                scanReminderCadence = .off
                showToast(AppLocalizer.string(.toastEnableNotificationsInSettings, locale: loc))
            } else if cadence != .off {
                showToast(AppLocalizer.format(.toastReminderScheduled, locale: loc, cadence.localizedTitle(in: loc)))
            } else {
                showToast(AppLocalizer.string(.toastReminderOff, locale: loc))
            }
        }
    }

    public func updateLowStorageThreshold(_ threshold: LowStorageAlertThreshold) {
        lowStorageThreshold = threshold
        if !isDemoMode {
            ScanScheduleManager.shared.saveLowStorageThreshold(threshold)
        }
        let loc = activeLocale
        if threshold != .off {
            Task {
                _ = await ScanScheduleManager.shared.evaluateAndNotifyIfLowStorage(
                    snapshot: storageSnapshot,
                    threshold: threshold,
                    estimatedReclaimableBytes: combinedReclaimableBytes,
                    isDemoMode: isDemoMode
                )
            }
            showToast(AppLocalizer.format(.toastLowStorageAlertSet, locale: loc, threshold.localizedTitle(in: loc)))
        } else {
            showToast(AppLocalizer.string(.toastLowStorageAlertOff, locale: loc))
        }
    }

    public func refreshCleanupLogExportFile() {
        cleanupLogShareURL = try? historyStore.writeExportLogFile(locale: activeLocale)
    }

    public func restoreQuarantinedHistoryEntry(_ entry: CleanupHistoryEntry) {
        let count = withPickedFolderAccess { historyStore.restoreQuarantinedEntry(id: entry.id) }
        syncCleanupHistoryState()
        let loc = activeLocale
        if isDemoMode {
            loadDemoDataset()
            _ = historyStore.restoreQuarantinedEntry(id: entry.id)
            syncCleanupHistoryState()
            showToast(AppLocalizer.format(.toastSimulatedRestoreQuarantined, locale: loc, entry.itemCount))
        } else if count > 0 {
            restoreBookmarkedFoldersAndScan()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast(AppLocalizer.format(.toastRestoredQuarantined, locale: loc, count))
        } else {
            showToast(AppLocalizer.string(.toastRestoreFailed, locale: loc))
        }
    }

    /// Permanently deletes quarantined files. The view asks for confirmation first.
    public func emptyQuarantine() {
        let freed = historyStore.emptyQuarantine()
        syncCleanupHistoryState()
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        let loc = activeLocale
        showToast(AppLocalizer.format(
            .toastQuarantineEmptied,
            locale: loc,
            ByteFormatting.string(fromByteCount: freed, locale: loc)
        ))
    }

    private func syncCleanupHistoryState() {
        cleanupEntries = historyStore.entries
        lifetimeReclaimedBytes = historyStore.totalLifetimeBytesFreed
        quarantinedBytes = isDemoMode ? 0 : historyStore.quarantinedBytes
        cleanupLogShareURL = try? historyStore.writeExportLogFile(locale: activeLocale)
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
        let loc = activeLocale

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
            showToast(AppLocalizer.format(
                .toastSimulatedSwipeTrash,
                locale: loc,
                ids.count,
                ByteFormatting.string(fromByteCount: bytes, locale: loc)
            ))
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
            showToast(AppLocalizer.format(.toastMovedSwipeTrash, locale: activeLocale, ids.count))
        } catch {
            showToast(AppLocalizer.string(.toastTrashCancelled, locale: activeLocale))
        }
    }

    // MARK: - 2. Hardware HEVC Video Compressor & Live Photo -> Still Converter

    public func compressVideoCandidate(_ video: MediaCandidate) async {
        guard !isOptimizingMedia else { return }
        let loc = activeLocale
        isOptimizingMedia = true
        optimizerProgressText = AppLocalizer.format(.progressHevcEncoding, locale: loc, video.localizedTitle(in: loc))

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
            let endLoc = activeLocale
            showToast(AppLocalizer.format(
                .toastSimulatedHevcSaved,
                locale: endLoc,
                ByteFormatting.string(fromByteCount: outcome.savedBytes, locale: endLoc),
                outcome.savingsPercent
            ))
            return
        }

        do {
            let outcome = try await MediaOptimizerService.shared.compressVideo(
                candidate: video,
                preset: selectedCompressionPreset
            )
            completedOptimizations.insert(outcome, at: 0)
            let removedOriginal = await trashOptimizedOriginals([video.id])
            _ = historyStore.record(
                kind: .videoCompression,
                itemCount: 1,
                bytesFreed: removedOriginal ? outcome.savedBytes : 0,
                itemTitles: ["\(video.title) (\(ByteFormatting.string(fromByteCount: outcome.beforeBytes)) → \(ByteFormatting.string(fromByteCount: outcome.afterBytes)))"],
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            let endLoc = activeLocale
            showToast(removedOriginal
                ? AppLocalizer.format(
                    .toastHevcSaved,
                    locale: endLoc,
                    ByteFormatting.string(fromByteCount: outcome.savedBytes, locale: endLoc),
                    outcome.savingsPercent
                )
                : AppLocalizer.string(.toastOriginalsKept, locale: endLoc))
        } catch {
            showToast(error.localizedDescription)
        }
        isOptimizingMedia = false
        optimizerProgressText = ""
    }

    /// Moves originals to Recently Deleted when the user asked for that. Returns `false` when the originals stay,
    /// either because the option is off or because the user declined the system prompt.
    private func trashOptimizedOriginals(_ ids: [String]) async -> Bool {
        guard stageOriginalsForTrashAfterOptimize, !ids.isEmpty else { return false }
        do {
            try await PhotoLibraryScanner.shared.moveAssetsToRecentlyDeleted(localIdentifiers: ids)
        } catch {
            return false
        }
        let removed = Set(ids)
        rawCandidates.removeAll { removed.contains($0.id) }
        selectedMediaIDs.subtract(removed)
        recomputeReport(resetSelection: false)
        return true
    }

    public func batchConvertLivePhotosToStills(_ livePhotos: [MediaCandidate]) async {
        guard !livePhotos.isEmpty, !isOptimizingMedia else { return }
        isOptimizingMedia = true
        optimizerProgressText = AppLocalizer.format(.progressExtractingStills, locale: activeLocale, livePhotos.count)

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
            let endLoc = activeLocale
            showToast(AppLocalizer.format(
                .toastSimulatedLiveToStill,
                locale: endLoc,
                livePhotos.count,
                ByteFormatting.string(fromByteCount: totalSaved, locale: endLoc)
            ))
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
        let removedOriginals = await trashOptimizedOriginals(convertedIDs)
        if !convertedIDs.isEmpty {
            _ = historyStore.record(
                kind: .livePhotoStillConversion,
                itemCount: convertedIDs.count,
                bytesFreed: removedOriginals ? totalSaved : 0,
                itemTitles: convertedTitles,
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
        }
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        isOptimizingMedia = false
        optimizerProgressText = ""
        let endLoc = activeLocale
        showToast(removedOriginals || convertedIDs.isEmpty
            ? AppLocalizer.format(
                .toastExtractedStills,
                locale: endLoc,
                convertedIDs.count,
                ByteFormatting.string(fromByteCount: totalSaved, locale: endLoc)
            )
            : AppLocalizer.string(.toastOriginalsKept, locale: endLoc))
    }

    public func squeezePhotoCandidate(_ photo: MediaCandidate) async {
        await batchSqueezePhotos([photo])
    }

    public func batchSqueezePhotos(_ photos: [MediaCandidate]) async {
        guard !photos.isEmpty, !isOptimizingMedia else { return }
        isOptimizingMedia = true
        optimizerProgressText = AppLocalizer.format(.progressSqueezingPhotos, locale: activeLocale, photos.count)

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
            let endLoc = activeLocale
            showToast(AppLocalizer.format(
                .toastSimulatedPhotoSqueeze,
                locale: endLoc,
                ByteFormatting.string(fromByteCount: totalSaved, locale: endLoc),
                photos.count
            ))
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

        let removedOriginals = await trashOptimizedOriginals(squeezedIDs)
        let endLoc = activeLocale
        if !squeezedIDs.isEmpty {
            _ = historyStore.record(
                kind: .photoSqueeze,
                itemCount: squeezedIDs.count,
                bytesFreed: removedOriginals ? totalSaved : 0,
                itemTitles: squeezedTitles,
                recoveryStatus: .optimizedCopySaved
            )
            syncCleanupHistoryState()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast(removedOriginals
                ? AppLocalizer.format(
                    .toastPhotoSqueezed,
                    locale: endLoc,
                    squeezedIDs.count,
                    ByteFormatting.string(fromByteCount: totalSaved, locale: endLoc)
                )
                : AppLocalizer.string(.toastOriginalsKept, locale: endLoc))
        } else {
            showToast(AppLocalizer.string(.toastPhotosAlreadyCompact, locale: endLoc))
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
            let loc = activeLocale
            showToast(AppLocalizer.format(
                .toastSimulatedFileSqueeze,
                locale: loc,
                item.fileName,
                ByteFormatting.string(fromByteCount: outcome.savedBytes, locale: loc),
                outcome.savingsPercent
            ))
            return
        }

        squeezePickedImageFile(item.url, matchedFileItemID: item.id)
    }

    public func squeezePickedImageFile(_ url: URL, matchedFileItemID: String? = nil) {
        let hasScope = url.startAccessingSecurityScopedResource()
        defer { if hasScope { url.stopAccessingSecurityScopedResource() } }

        do {
            let quarantinesOriginal = stageOriginalsForTrashAfterOptimize
            let (result, outputURL, _) = try withPickedFolderAccess {
                try ImageSqueezer.squeezeImageFile(
                    at: url,
                    preset: selectedPhotoSqueezePreset,
                    historyStore: quarantinesOriginal ? historyStore : nil
                )
            }
            let outcome = MediaOptimizationOutcome(
                id: matchedFileItemID ?? outputURL.path,
                title: outputURL.lastPathComponent,
                beforeBytes: result.beforeBytes,
                afterBytes: result.afterBytes
            )
            completedOptimizations.insert(outcome, at: 0)
            if let matchedFileItemID, quarantinesOriginal {
                fileItems.removeAll { $0.id == matchedFileItemID }
                selectedFileIDs.remove(matchedFileItemID)
            }
            if !quarantinesOriginal {
                _ = historyStore.record(
                    kind: .photoSqueeze,
                    itemCount: 1,
                    bytesFreed: 0,
                    itemTitles: ["\(url.lastPathComponent) → \(outputURL.lastPathComponent)"],
                    recoveryStatus: .optimizedCopySaved
                )
            }
            syncCleanupHistoryState()
            restoreBookmarkedFoldersAndScan()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            let loc = activeLocale
            showToast(quarantinesOriginal
                ? AppLocalizer.format(
                    .toastFileSqueezed,
                    locale: loc,
                    url.lastPathComponent,
                    ByteFormatting.string(fromByteCount: result.savedBytes, locale: loc),
                    result.savingsPercent
                )
                : AppLocalizer.string(.toastOriginalsKept, locale: loc))
        } catch {
            showToast(error.localizedDescription)
        }
    }

    // MARK: - 3. Calendar Spam Shield Actions

    public func scanCalendarSpam() async {
        let loc = activeLocale
        if isDemoMode {
            calendarSpamReport = CalendarSpamScanner.analyze(
                calendars: DemoLibrary.calendarRecords(),
                events: DemoLibrary.calendarEvents()
            )
            hasScannedCalendars = true
            showToast(AppLocalizer.format(.toastDemoCalendarScanned, locale: loc, calendarSpamReport.flaggedEvents.count))
            return
        }

        let granted = await CalendarSpamService.shared.requestFullAccess()
        guard granted else {
            showToast(AppLocalizer.string(.toastGrantCalendarAccess, locale: activeLocale))
            return
        }
        calendarSpamReport = CalendarSpamService.shared.scanLocalCalendars()
        hasScannedCalendars = true
        showToast(AppLocalizer.format(.toastCalendarScanComplete, locale: activeLocale, calendarSpamReport.totalThreatCount))
    }

    public func purgeRemovableSpamEvents() {
        let removableIDs = calendarSpamReport.removableEvents.map(\.id)
        guard !removableIDs.isEmpty else { return }
        let loc = activeLocale

        if isDemoMode {
            let remaining = calendarSpamReport.readOnlySubscriptionEvents
            calendarSpamReport = CalendarSpamReport(
                suspiciousSubscribedCalendars: calendarSpamReport.suspiciousSubscribedCalendars,
                flaggedEvents: remaining
            )
            showToast(AppLocalizer.format(.toastSimulatedPurgeSpam, locale: loc, removableIDs.count))
            return
        }

        do {
            let count = try CalendarSpamService.shared.removeSpamEvents(identifiers: removableIDs)
            calendarSpamReport = CalendarSpamService.shared.scanLocalCalendars()
            showToast(AppLocalizer.format(.toastPurgedSpamEvents, locale: loc, count))
        } catch {
            showToast(AppLocalizer.format(.toastPurgeSpamFailed, locale: loc, error.localizedDescription))
        }
    }

    // MARK: - 4. Smart Contacts Declutter & Mandatory .vcf Backup Actions

    public func scanContacts() async {
        if isDemoMode {
            demoContactRecords = DemoLibrary.contactRecords()
            contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
            hasScannedContacts = true
            showToast(AppLocalizer.format(
                .toastContactsScanDemo,
                locale: activeLocale,
                contactsReport.duplicateClusters.count,
                contactsReport.incompleteContacts.count
            ))
            return
        }

        let granted = await ContactsDeclutterService.shared.requestAccess()
        guard granted else {
            showToast(AppLocalizer.string(.toastGrantContactsAccess, locale: activeLocale))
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
        let loc = activeLocale

        if isDemoMode {
            let vcardData = ContactsDeclutterEngine.serializeVCardSnapshot(contacts: demoContactRecords)
            if let snap = try? demoContactsVault.saveSnapshot(
                vcardData: vcardData,
                contactCount: demoContactRecords.count
            ) {
                contactsBackups = demoContactsVault.listBackups()
                let redundantIDs = Set(clusters.flatMap { $0.mergedPreview.redundantContactIDs })
                demoContactRecords.removeAll { redundantIDs.contains($0.id) }
                contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
                showToast(AppLocalizer.format(.toastDemoMergedContacts, locale: loc, snap.fileName, clusters.count))
            }
            return
        }

        do {
            let snap = try ContactsDeclutterService.shared.backupAndMerge(clusters: clusters)
            contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
            contactsReport = (try? ContactsDeclutterService.shared.scanLocalContacts())
                ?? ContactsDeclutterReport(duplicateClusters: [], incompleteContacts: [])
            showToast(AppLocalizer.format(.toastMergedContacts, locale: loc, snap.contactCount, clusters.count))
        } catch {
            showToast(error.localizedDescription)
        }
    }

    public func backupAndRemoveIncompleteContacts() {
        let ids = contactsReport.removableEmptyShells.map(\.id)
        guard !ids.isEmpty else { return }
        let loc = activeLocale

        if isDemoMode {
            let vcardData = ContactsDeclutterEngine.serializeVCardSnapshot(contacts: demoContactRecords)
            if (try? demoContactsVault.saveSnapshot(
                vcardData: vcardData,
                contactCount: demoContactRecords.count
            )) != nil {
                contactsBackups = demoContactsVault.listBackups()
                let idSet = Set(ids)
                demoContactRecords.removeAll { idSet.contains($0.id) }
                contactsReport = ContactsDeclutterEngine.analyze(contacts: demoContactRecords)
                showToast(AppLocalizer.format(.toastDemoRemovedIncompleteContacts, locale: loc, ids.count))
            }
            return
        }

        do {
            _ = try ContactsDeclutterService.shared.backupAndDeleteIncomplete(contactIDs: ids)
            contactsBackups = ContactsDeclutterService.shared.backupVault.listBackups()
            contactsReport = (try? ContactsDeclutterService.shared.scanLocalContacts())
                ?? ContactsDeclutterReport(duplicateClusters: [], incompleteContacts: [])
            showToast(AppLocalizer.format(.toastRemovedIncompleteContacts, locale: loc, ids.count))
        } catch {
            showToast(error.localizedDescription)
        }
    }

    public func restoreContactsBackup(_ item: ContactsBackupItem) {
        let loc = activeLocale
        if isDemoMode {
            loadDemoDataset()
            showToast(AppLocalizer.format(.toastDemoRestoredContacts, locale: loc, item.contactCount, item.fileName))
            return
        }
        do {
            let count = try ContactsDeclutterService.shared.restoreContacts(from: item)
            contactsReport = (try? ContactsDeclutterService.shared.scanLocalContacts()) ?? contactsReport
            showToast(AppLocalizer.format(.toastRestoredContacts, locale: loc, count))
        } catch {
            showToast(AppLocalizer.format(.toastRestoreContactsFailed, locale: loc, error.localizedDescription))
        }
    }

    // MARK: - 5. Privacy EXIF / GPS Scrubber & Clipboard Sanitizer

    public func scrubPickedImageData(_ data: Data, suggestedName: String = "CleanPhoto.jpg") {
        let loc = activeLocale
        lastMetadataSummary = PrivacyHygieneEngine.inspectImageMetadata(data: data, locale: loc)
        do {
            let cleanBytes = try PrivacyHygieneEngine.scrubImageMetadata(data: data)
            let outURL = FileManager.default.temporaryDirectory.appendingPathComponent("Scrubbed-\(suggestedName)")
            try cleanBytes.write(to: outURL, options: [.atomic])
            scrubbedShareFileURL = outURL
            scrubbedFileLabel = outURL.lastPathComponent
            showToast(AppLocalizer.string(.toastStrippedPhotoMetadata, locale: loc))
        } catch {
            showToast(error.localizedDescription)
        }
    }

    public func scrubPickedPDFFile(_ url: URL) {
        let hasScope = url.startAccessingSecurityScopedResource()
        defer { if hasScope { url.stopAccessingSecurityScopedResource() } }
        let loc = activeLocale
        guard let data = try? Data(contentsOf: url),
              let cleanData = try? PrivacyHygieneEngine.scrubPDFMetadata(data: data)
        else {
            showToast(AppLocalizer.string(.toastCouldNotScrubPDF, locale: loc))
            return
        }
        let outURL = FileManager.default.temporaryDirectory.appendingPathComponent("Scrubbed-\(url.lastPathComponent)")
        try? cleanData.write(to: outURL, options: [.atomic])
        scrubbedShareFileURL = outURL
        scrubbedFileLabel = outURL.lastPathComponent
        showToast(AppLocalizer.string(.toastStrippedPDFMetadata, locale: loc))
    }

    public func sanitizeClipboardTrackingLinks() {
        let loc = activeLocale
        let current = UIPasteboard.general.string ?? (isDemoMode ? DemoLibrary.sampleDirtyClipboardURL() : "")
        guard !current.isEmpty else {
            showToast(AppLocalizer.string(.toastClipboardEmpty, locale: loc))
            return
        }
        let result = PrivacyHygieneEngine.sanitizeTrackingURLs(in: current)
        lastClipboardSanitizeResult = result
        if result.didModify {
            UIPasteboard.general.string = result.cleanedText
            showToast(AppLocalizer.format(.toastStrippedTrackingTags, locale: loc, result.removedParameters.count))
        } else {
            showToast(AppLocalizer.string(.toastLinkAlreadyClean, locale: loc))
        }
    }

    public func wipeClipboard() {
        UIPasteboard.general.items = []
        lastClipboardSanitizeResult = nil
        showToast(AppLocalizer.string(.toastClipboardWiped, locale: activeLocale))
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
        let loc = activeLocale
        showToast(AppLocalizer.format(.toastProtectedInVault, locale: loc, candidate.localizedTitle(in: loc)))
    }

    public func protectFile(_ item: FileClutterItem) {
        vaultStore.protectFile(item)
        selectedFileIDs.remove(item.id)
        fileItems.removeAll { $0.id == item.id }
        protectedEntries = vaultStore.entries
        showToast(AppLocalizer.format(.toastProtectedInVault, locale: activeLocale, item.fileName))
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
        let loc = activeLocale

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
            showToast(AppLocalizer.format(
                .toastSimulatedMediaDeleted,
                locale: loc,
                idsToDelete.count,
                ByteFormatting.string(fromByteCount: reclaimed, locale: loc)
            ))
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
            showToast(AppLocalizer.format(.toastMovedMediaToRecentlyDeleted, locale: activeLocale, idsToDelete.count))
        } catch {
            showToast(AppLocalizer.string(.toastCleanupCancelled, locale: activeLocale))
        }
    }

    public func removeSelectedFiles() {
        guard !selectedFileIDs.isEmpty else { return }
        let targetItems = fileItems.filter { selectedFileIDs.contains($0.id) }
        let bytes = selectedFilesBytes
        let loc = activeLocale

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
            showToast(AppLocalizer.format(
                .toastSimulatedFilesQuarantined,
                locale: loc,
                targetItems.count,
                ByteFormatting.string(fromByteCount: bytes, locale: loc)
            ))
            return
        }

        if let entry = withPickedFolderAccess({ historyStore.quarantineAndRecordFiles(targetItems) }) {
            var movedPaths = Set<String>()
            if case .quarantinedFiles(let files) = entry.recoveryStatus {
                movedPaths = Set(files.map(\.originalPath))
            }
            fileItems.removeAll { movedPaths.contains($0.url.path) }
            selectedFileIDs.formIntersection(fileItems.map(\.id))
            syncCleanupHistoryState()
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
            showToast(AppLocalizer.format(
                .toastFilesQuarantined,
                locale: loc,
                entry.itemCount,
                ByteFormatting.string(fromByteCount: entry.bytesFreed, locale: loc)
            ))
        } else {
            showToast(AppLocalizer.string(.toastFilesQuarantineFailed, locale: loc))
        }
    }

    // MARK: - Security-Scoped Folder Scanning (`On My iPhone` / `Downloads`)

    public func handlePickedFolder(_ folderURL: URL) {
        if isDemoMode {
            disableDemoMode()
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
        let urls = bookmarkedFolders()
        if !urls.isEmpty {
            scanFolders(urls)
        }
    }

    private func bookmarkedFolders() -> [URL] {
        let bookmarks = (UserDefaults.standard.array(forKey: bookmarkDefaultsKey) as? [Data]) ?? []
        return bookmarks.compactMap { data in
            var stale = false
            return try? URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale)
        }
    }

    /// Runs `work` with access to every folder the user has picked. iOS grants access to the folder, not to the
    /// files inside it, so moving or restoring a single file needs its folder opened first.
    private func withPickedFolderAccess<T>(_ work: () throws -> T) rethrows -> T {
        let opened = bookmarkedFolders().filter { $0.startAccessingSecurityScopedResource() }
        defer { opened.forEach { $0.stopAccessingSecurityScopedResource() } }
        return try work()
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
