import Foundation

public enum ByteFormatting {
    public static func string(fromByteCount bytes: Int64) -> String {
        let clamped = max(Int64(0), bytes)
        let units = ["B", "KB", "MB", "GB", "TB"]
        if clamped < 1000 {
            return "\(clamped) B"
        }
        var value = Double(clamped)
        var unitIndex = 0
        while value >= 999.5 && unitIndex < units.count - 1 {
            value /= 1000.0
            unitIndex += 1
        }
        if value >= 100 || unitIndex <= 1 {
            return String(format: "%.0f %@", value, units[unitIndex])
        } else {
            return String(format: "%.1f %@", value, units[unitIndex])
        }
    }
}

public enum DeclutterCategory: String, CaseIterable, Codable, Sendable, Identifiable {
    case similarBursts
    case screenshots
    case largeVideos
    case blurry
    case livePhotos

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .similarBursts: return "Similar & Bursts"
        case .screenshots: return "Screenshots & Recordings"
        case .largeVideos: return "Oversized 4K Videos"
        case .blurry: return "Blurry & Accidental"
        case .livePhotos: return "Heavy Live Photos"
        }
    }

    public var subtitle: String {
        switch self {
        case .similarBursts: return "Keeps sharpest shot, flags redundant burst copies"
        case .screenshots: return "Old screen captures & high-bitrate recordings"
        case .largeVideos: return "4K60, ProRes & slow-mo clips ranked largest-first"
        case .blurry: return "Low edge-sharpness & pocket-blur captures"
        case .livePhotos: return "Paired motion-video frames occupying extra space"
        }
    }

    public var symbolName: String {
        switch self {
        case .similarBursts: return "photo.stack.fill"
        case .screenshots: return "camera.viewfinder"
        case .largeVideos: return "film.stack"
        case .blurry: return "aqi.medium"
        case .livePhotos: return "livephoto"
        }
    }

    public var preselectByDefault: Bool {
        switch self {
        case .similarBursts, .screenshots:
            return true
        case .largeVideos, .blurry, .livePhotos:
            return false
        }
    }

    /// Plain-language "Why this is safe" guarantee surfaced in category cards and review sheets.
    public var safetyReason: String {
        switch self {
        case .similarBursts:
            return "Highest-sharpness Best Shot stays unselected; removed copies stay recoverable in iOS Photos → Recently Deleted for 30 days."
        case .screenshots:
            return "Only flags screen captures and screen recordings; every removed item stays recoverable in iOS Photos → Recently Deleted for 30 days."
        case .largeVideos:
            return "Opt-in review only — never auto-selected; compress via HEVC to keep the full clip or recover from Recently Deleted for 30 days."
        case .blurry:
            return "Opt-in review only — flags low edge-sharpness captures while keeping every item recoverable in Recently Deleted for 30 days."
        case .livePhotos:
            return "Opt-in review only — extract a full-resolution crisp still first or recover the original Live Photo for 30 days."
        }
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .similarBursts: return AppLocalizer.string(.catSimilarTitle, locale: locale)
        case .screenshots: return AppLocalizer.string(.catScreenshotsTitle, locale: locale)
        case .largeVideos: return AppLocalizer.string(.catLargeVideosTitle, locale: locale)
        case .blurry: return AppLocalizer.string(.catBlurryTitle, locale: locale)
        case .livePhotos: return AppLocalizer.string(.catLivePhotosTitle, locale: locale)
        }
    }

    public func localizedSubtitle(in locale: AppLocale) -> String {
        switch self {
        case .similarBursts: return AppLocalizer.string(.catSimilarSubtitle, locale: locale)
        case .screenshots: return AppLocalizer.string(.catScreenshotsSubtitle, locale: locale)
        case .largeVideos: return AppLocalizer.string(.catLargeVideosSubtitle, locale: locale)
        case .blurry: return AppLocalizer.string(.catBlurrySubtitle, locale: locale)
        case .livePhotos: return AppLocalizer.string(.catLivePhotosSubtitle, locale: locale)
        }
    }

    public func localizedSafetyReason(in locale: AppLocale) -> String {
        switch self {
        case .similarBursts: return AppLocalizer.string(.catSimilarSafety, locale: locale)
        case .screenshots: return AppLocalizer.string(.catScreenshotsSafety, locale: locale)
        case .largeVideos: return AppLocalizer.string(.catLargeVideosSafety, locale: locale)
        case .blurry: return AppLocalizer.string(.catBlurrySafety, locale: locale)
        case .livePhotos: return AppLocalizer.string(.catLivePhotosSafety, locale: locale)
        }
    }
}

public enum SyntheticSceneStyle: String, Codable, Sendable, Hashable {
    case goldenGateBurstA
    case goldenGateBurstB
    case goldenGateBurstC
    case goldenGateBurstD
    case espressoPortraitSharp
    case espressoPortraitSoft
    case espressoPortraitTilt
    case coastalCliffBurstA
    case coastalCliffBurstB
    case coastalCliffBurstC
    case kyotoNeonSharp
    case kyotoNeonSoft
    case kyotoNeonShake
    case whiteboardSharp
    case whiteboardDuplicate
    case alpineRidgeSharp
    case alpineRidgeWide
    case alpineRidgeHaze
    case screenshotBoardingPass
    case screenshotOrderReceipt
    case screenshotWifiQR
    case screenshotChatMeme
    case screenshotAppReceipt
    case screenRecordingGameplay
    case pocketBlurStreet
    case motionBlurTaxi
    case defocusedReceipt
    case accidentalFloor
    case cinemaMountain4K
    case concertStage4K
    case droneCoastline4K
    case backyardSlowMo
    case livePhotoPuppy
    case livePhotoBeachWave
    case livePhotoCandle
    case livePhotoRainWindow
}

public struct MediaCandidate: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let category: DeclutterCategory
    public let byteSize: Int64
    public let pixelWidth: Int
    public let pixelHeight: Int
    public let createdAt: Date
    public let durationSeconds: Double?
    public let dHash: UInt64
    public let sharpnessScore: Double
    public let isScreenshot: Bool
    public let isScreenRecording: Bool
    public let isLivePhoto: Bool
    public let isVideo: Bool
    public let syntheticScene: SyntheticSceneStyle?

    public init(
        id: String,
        title: String,
        subtitle: String,
        category: DeclutterCategory,
        byteSize: Int64,
        pixelWidth: Int,
        pixelHeight: Int,
        createdAt: Date,
        durationSeconds: Double? = nil,
        dHash: UInt64,
        sharpnessScore: Double,
        isScreenshot: Bool = false,
        isScreenRecording: Bool = false,
        isLivePhoto: Bool = false,
        isVideo: Bool = false,
        syntheticScene: SyntheticSceneStyle? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.category = category
        self.byteSize = byteSize
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.createdAt = createdAt
        self.durationSeconds = durationSeconds
        self.dHash = dHash
        self.sharpnessScore = sharpnessScore
        self.isScreenshot = isScreenshot
        self.isScreenRecording = isScreenRecording
        self.isLivePhoto = isLivePhoto
        self.isVideo = isVideo
        self.syntheticScene = syntheticScene
    }

    public var pixelCount: Int64 {
        Int64(pixelWidth) * Int64(pixelHeight)
    }

    public var megapixelsString: String {
        let mp = Double(pixelCount) / 1_000_000.0
        if mp >= 10 {
            return String(format: "%.0f MP", mp)
        }
        return String(format: "%.1f MP", mp)
    }

    public var resolutionLabel: String {
        "\(pixelWidth)×\(pixelHeight)"
    }

    public var formattedSize: String {
        ByteFormatting.string(fromByteCount: byteSize)
    }

    public var formattedDuration: String? {
        guard let durationSeconds, durationSeconds > 0 else { return nil }
        let total = Int(durationSeconds.rounded())
        let mins = total / 60
        let secs = total % 60
        return String(format: "%d:%02d", mins, secs)
    }

    /// Composite quality ranking combining Laplacian sharpness and resolution megapixels.
    public var qualityRankScore: Double {
        let megapixelBonus = min(48.0, Double(pixelCount) / 1_000_000.0) * 0.65
        let liveBonus = isLivePhoto ? 2.0 : 0.0
        return sharpnessScore + megapixelBonus + liveBonus
    }
}

public struct SimilarityCluster: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let capturedWindowDescription: String
    public let bestShot: MediaCandidate
    public let redundantCopies: [MediaCandidate]
    public let similarityByCandidateID: [String: Int]

    public init(
        id: String,
        title: String,
        capturedWindowDescription: String,
        bestShot: MediaCandidate,
        redundantCopies: [MediaCandidate],
        similarityByCandidateID: [String: Int]
    ) {
        self.id = id
        self.title = title
        self.capturedWindowDescription = capturedWindowDescription
        self.bestShot = bestShot
        self.redundantCopies = redundantCopies
        self.similarityByCandidateID = similarityByCandidateID
    }

    public var totalShotsCount: Int {
        1 + redundantCopies.count
    }

    public var reclaimableBytes: Int64 {
        redundantCopies.reduce(0) { $0 + $1.byteSize }
    }

    public var formattedReclaimable: String {
        ByteFormatting.string(fromByteCount: reclaimableBytes)
    }

    public func similarityPercent(for candidateID: String) -> Int {
        similarityByCandidateID[candidateID] ?? 95
    }
}

public enum FileClutterReason: String, Codable, Sendable, Hashable, CaseIterable {
    case exactDuplicate
    case oversizedImage
    case largeArchiveOrMedia
    case staleDownload

    public var badgeTitle: String {
        switch self {
        case .exactDuplicate: return "Exact SHA-256 Duplicate"
        case .oversizedImage: return "Oversized Image > 4 MB"
        case .largeArchiveOrMedia: return "Large >= 25 MB"
        case .staleDownload: return "Stale >= 60 Days"
        }
    }

    public var symbolName: String {
        switch self {
        case .exactDuplicate: return "doc.on.doc.fill"
        case .oversizedImage: return "photo.badge.arrow.down.fill"
        case .largeArchiveOrMedia: return "internaldrive.fill"
        case .staleDownload: return "clock.arrow.circlepath"
        }
    }

    /// Plain-language "Why this is safe" guarantee surfaced on file clutter cards.
    public var safetyReason: String {
        switch self {
        case .exactDuplicate:
            return "Verified byte-identical via full streaming SHA-256 hash; the earliest original file is kept untouched and removals are quarantined for 1-tap restore."
        case .oversizedImage:
            return "Opt-in review only — squeeze via ImageIO to HEIC/JPEG while quarantining the uncompressed original locally for 1-tap restore."
        case .largeArchiveOrMedia:
            return "Opt-in review only — never auto-selected; moved into ClearMyiPhone's local Recovery Quarantine first for 1-tap restore."
        case .staleDownload:
            return "Opt-in review only for downloads untouched >= 60 days; quarantined locally for 1-tap restore before permanent removal."
        }
    }

    public func localizedBadgeTitle(in locale: AppLocale) -> String {
        switch self {
        case .exactDuplicate: return AppLocalizer.string(.reasonExactDuplicateBadge, locale: locale)
        case .oversizedImage: return AppLocalizer.string(.reasonOversizedImageBadge, locale: locale)
        case .largeArchiveOrMedia: return AppLocalizer.string(.reasonLargeFileBadge, locale: locale)
        case .staleDownload: return AppLocalizer.string(.reasonStaleDownloadBadge, locale: locale)
        }
    }

    public func localizedSafetyReason(in locale: AppLocale) -> String {
        switch self {
        case .exactDuplicate: return AppLocalizer.string(.reasonExactDuplicateSafety, locale: locale)
        case .oversizedImage: return AppLocalizer.string(.reasonOversizedImageSafety, locale: locale)
        case .largeArchiveOrMedia: return AppLocalizer.string(.reasonLargeFileSafety, locale: locale)
        case .staleDownload: return AppLocalizer.string(.reasonStaleDownloadSafety, locale: locale)
        }
    }
}

public struct FileClutterItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let url: URL
    public let relativePath: String
    public let fileName: String
    public let byteSize: Int64
    public let modifiedAt: Date
    public let reasons: Set<FileClutterReason>
    public let sha256Hex: String?
    public let duplicateOfRelativePath: String?

    public init(
        id: String,
        url: URL,
        relativePath: String,
        fileName: String,
        byteSize: Int64,
        modifiedAt: Date,
        reasons: Set<FileClutterReason>,
        sha256Hex: String? = nil,
        duplicateOfRelativePath: String? = nil
    ) {
        self.id = id
        self.url = url
        self.relativePath = relativePath
        self.fileName = fileName
        self.byteSize = byteSize
        self.modifiedAt = modifiedAt
        self.reasons = reasons
        self.sha256Hex = sha256Hex
        self.duplicateOfRelativePath = duplicateOfRelativePath
    }

    public var formattedSize: String {
        ByteFormatting.string(fromByteCount: byteSize)
    }

    public var primaryReason: FileClutterReason {
        if reasons.contains(.exactDuplicate) { return .exactDuplicate }
        if reasons.contains(.oversizedImage) { return .oversizedImage }
        if reasons.contains(.largeArchiveOrMedia) { return .largeArchiveOrMedia }
        return .staleDownload
    }

    public var isCompressibleImage: Bool {
        reasons.contains(.oversizedImage) || ImageSqueezer.isCompressibleImageFile(url: url, byteSize: byteSize)
    }
}

public enum ThermalLevel: String, Codable, Sendable, Equatable {
    case nominal = "Nominal"
    case fair = "Warm"
    case serious = "Elevated"
    case critical = "Critical"

    public var statusDescription: String {
        switch self {
        case .nominal: return "Cool & optimal for on-device photo hashing"
        case .fair: return "Slightly warm — normal background activity"
        case .serious: return "High thermal load — pause 4K rendering"
        case .critical: return "Thermal throttling active — let iPhone cool down"
        }
    }
}

public struct StorageSnapshot: Sendable, Equatable {
    public let totalBytes: Int64
    public let usedBytes: Int64
    public let availableImportantBytes: Int64
    public let availableOpportunisticBytes: Int64
    public let purgeableSystemBytes: Int64
    public let thermalLevel: ThermalLevel
    public let isLowPowerModeEnabled: Bool

    public init(
        totalBytes: Int64,
        usedBytes: Int64,
        availableImportantBytes: Int64,
        availableOpportunisticBytes: Int64,
        purgeableSystemBytes: Int64,
        thermalLevel: ThermalLevel,
        isLowPowerModeEnabled: Bool
    ) {
        self.totalBytes = max(1, totalBytes)
        self.usedBytes = max(0, usedBytes)
        self.availableImportantBytes = max(0, availableImportantBytes)
        self.availableOpportunisticBytes = max(0, availableOpportunisticBytes)
        self.purgeableSystemBytes = max(0, purgeableSystemBytes)
        self.thermalLevel = thermalLevel
        self.isLowPowerModeEnabled = isLowPowerModeEnabled
    }

    public var usedFraction: Double {
        min(1.0, max(0.0, Double(usedBytes) / Double(totalBytes)))
    }

    public var purgeableFraction: Double {
        min(max(0.0, 1.0 - usedFraction), Double(purgeableSystemBytes) / Double(totalBytes))
    }

    public var usedPercentageInt: Int {
        Int((usedFraction * 100.0).rounded())
    }
}
