import Foundation
import Observation
import Photos
import SwiftUI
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

    public var fileItems: [FileClutterItem] = []
    public var selectedFileIDs: Set<String> = []
    public var scannedFolderLabels: [String] = []
    public var fileFilter: FileFilterOption = .all

    public var storageSnapshot: StorageSnapshot
    public var protectedEntries: [ProtectedEntry] = []

    public var activeCategoryDetail: DeclutterCategory?
    public var isVaultSheetPresented: Bool = false
    public var toastMessage: String?

    private let vaultStore: ProtectedVaultStore
    private let bookmarkDefaultsKey = "ClearMyiPhone.FolderBookmarks"

    public enum FileFilterOption: String, CaseIterable, Identifiable {
        case all = "All Clutter"
        case duplicates = "SHA-256 Duplicates"
        case large = "Large >= 25 MB"
        case stale = "Stale >= 60d"

        public var id: String { rawValue }
    }

    public init() {
        self.vaultStore = ProtectedVaultStore()
        self.storageSnapshot = StorageHealthMonitor.currentSnapshot()
        self.protectedEntries = vaultStore.entries
        self.photoAuthStatus = PhotoLibraryScanner.shared.authorizationStatus()

        let args = CommandLine.arguments
        let envTab = ProcessInfo.processInfo.environment["CLEARMYIPHONE_DEMO_TAB"]
        var requestedTab: AppTab?

        for arg in args {
            if arg == "--demo" {
                self.isDemoMode = true
            } else if arg.hasPrefix("--demo-tab=") {
                let raw = String(arg.dropFirst("--demo-tab=".count)).lowercased()
                requestedTab = Self.parseTab(raw)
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
        } else {
            restoreBookmarkedFoldersAndScan()
            if photoAuthStatus == .authorized || photoAuthStatus == .limited {
                Task { await runSmartScan() }
            }
        }
    }

    private static func parseTab(_ raw: String) -> AppTab? {
        switch raw {
        case "declutter", "smart", "home": return .declutter
        case "similar", "duplicates", "bursts": return .similar
        case "files", "downloads": return .files
        case "health", "storage": return .health
        default: return nil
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

    public var filteredFileItems: [FileClutterItem] {
        switch fileFilter {
        case .all:
            return fileItems
        case .duplicates:
            return fileItems.filter { $0.reasons.contains(.exactDuplicate) }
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

    // MARK: - Demo & Live Scanning

    public func enableDemoMode() {
        isDemoMode = true
        loadDemoDataset()
        showToast("Demo Library loaded — removals are simulated safely")
    }

    public func disableDemoMode() {
        isDemoMode = false
        rawCandidates = []
        fileItems = []
        selectedMediaIDs = []
        selectedFileIDs = []
        scannedFolderLabels = []
        hasCompletedInitialScan = false
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        photoAuthStatus = PhotoLibraryScanner.shared.authorizationStatus()
        recomputeReport(resetSelection: true)
        restoreBookmarkedFoldersAndScan()
        if photoAuthStatus == .authorized || photoAuthStatus == .limited {
            Task { await runSmartScan() }
        }
    }

    public func loadDemoDataset() {
        storageSnapshot = DemoLibrary.storageSnapshot()
        rawCandidates = DemoLibrary.mediaCandidates()
        recomputeReport(resetSelection: true)

        let protectedPaths = vaultStore.protectedFilePaths
        fileItems = DemoLibrary.fileClutterItems().filter { !protectedPaths.contains($0.id) }
        selectedFileIDs = Set(fileItems.filter { $0.reasons.contains(.exactDuplicate) }.map(\.id))
        scannedFolderLabels = ["On My iPhone / Downloads", "On My iPhone / Chrome"]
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

        let scanned = await PhotoLibraryScanner.shared.scanLocalLibrary { [weak self] progress, stage in
            Task { @MainActor in
                self?.scanProgress = max(0.05, progress)
                self?.scanStageText = stage
            }
        }

        rawCandidates = scanned
        recomputeReport(resetSelection: true)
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
        } else {
            let validIDs = Set(nextReport.allFlaggedCandidatesByID.keys)
            selectedMediaIDs = selectedMediaIDs.intersection(validIDs)
        }
        protectedEntries = vaultStore.entries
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

        if isDemoMode {
            rawCandidates.removeAll { selectedMediaIDs.contains($0.id) }
            selectedMediaIDs.removeAll()
            recomputeReport(resetSelection: false)
            showToast("Simulated moving \(idsToDelete.count) items (\(ByteFormatting.string(fromByteCount: reclaimed))) to Recently Deleted")
            return
        }

        do {
            try await PhotoLibraryScanner.shared.moveAssetsToRecentlyDeleted(localIdentifiers: idsToDelete)
            rawCandidates.removeAll { selectedMediaIDs.contains($0.id) }
            selectedMediaIDs.removeAll()
            recomputeReport(resetSelection: false)
            storageSnapshot = StorageHealthMonitor.currentSnapshot()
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
            showToast("Simulated removing \(targetItems.count) files (\(ByteFormatting.string(fromByteCount: bytes)))")
            return
        }

        var removedCount = 0
        for item in targetItems {
            let accessed = item.url.startAccessingSecurityScopedResource()
            defer { if accessed { item.url.stopAccessingSecurityScopedResource() } }
            if (try? FileManager.default.removeItem(at: item.url)) != nil {
                removedCount += 1
                fileItems.removeAll { $0.id == item.id }
                selectedFileIDs.remove(item.id)
            }
        }
        storageSnapshot = StorageHealthMonitor.currentSnapshot()
        showToast("Removed \(removedCount) clutter files (\(ByteFormatting.string(fromByteCount: bytes)))")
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
