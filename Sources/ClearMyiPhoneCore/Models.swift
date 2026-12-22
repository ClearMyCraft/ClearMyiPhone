import Foundation

public enum ByteFormatting {
    public static func string(fromByteCount bytes: Int64) -> String {
        string(fromByteCount: bytes, locale: .en)
    }

    public static func string(fromByteCount bytes: Int64, locale: AppLocale) -> String {
        let clamped = max(Int64(0), bytes)
        let units: [String]
        let usesCommaDecimal: Bool

        switch locale {
        case .fr:
            units = ["o", "Ko", "Mo", "Go", "To"]
            usesCommaDecimal = true
        case .es, .de:
            units = ["B", "KB", "MB", "GB", "TB"]
            usesCommaDecimal = true
        case .en, .ja, .zhHans:
            units = ["B", "KB", "MB", "GB", "TB"]
            usesCommaDecimal = false
        }

        if clamped < 1000 {
            return "\(clamped) \(units[0])"
        }
        var value = Double(clamped)
        var unitIndex = 0
        while value >= 999.5 && unitIndex < units.count - 1 {
            value /= 1000.0
            unitIndex += 1
        }
        let rawNumber: String
        if value >= 100 || unitIndex <= 1 {
            rawNumber = String(format: "%.0f", value)
        } else {
            let formatted = String(format: "%.1f", value)
            rawNumber = usesCommaDecimal ? formatted.replacingOccurrences(of: ".", with: ",") : formatted
        }
        return "\(rawNumber) \(units[unitIndex])"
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
        localizedTitle(in: .en)
    }

    public var subtitle: String {
        localizedSubtitle(in: .en)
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
        localizedSafetyReason(in: .en)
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
    /// `false` when no thumbnail could be read (for example an iCloud-only photo), so `dHash` says nothing
    /// about the picture and must never be used to call it a duplicate.
    public let hasReliableHash: Bool
    /// Photos marked as a favorite are never preselected for removal.
    public let isFavorite: Bool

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
        syntheticScene: SyntheticSceneStyle? = nil,
        hasReliableHash: Bool = true,
        isFavorite: Bool = false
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
        self.hasReliableHash = hasReliableHash
        self.isFavorite = isFavorite
    }

    public var pixelCount: Int64 {
        Int64(pixelWidth) * Int64(pixelHeight)
    }

    public var megapixelsString: String {
        localizedMegapixelsString(in: .en)
    }

    public func localizedMegapixelsString(in locale: AppLocale) -> String {
        let mp = Double(pixelCount) / 1_000_000.0
        let unit = (locale == .fr) ? "Mpx" : "MP"
        if mp >= 10 {
            return String(format: "%.0f %@", mp, unit)
        }
        let num = String(format: "%.1f", mp)
        let localizedNum = (locale == .es || locale == .de || locale == .fr)
            ? num.replacingOccurrences(of: ".", with: ",")
            : num
        return "\(localizedNum) \(unit)"
    }

    public var resolutionLabel: String {
        "\(pixelWidth)×\(pixelHeight)"
    }

    public var formattedSize: String {
        ByteFormatting.string(fromByteCount: byteSize)
    }

    public func localizedFormattedSize(in locale: AppLocale) -> String {
        ByteFormatting.string(fromByteCount: byteSize, locale: locale)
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

    public func localizedTitle(in locale: AppLocale) -> String {
        if let demoTitle = DemoLocalization.localizedMediaTitle(id: id, locale: locale) {
            return demoTitle
        }
        switch title {
        case "iPhone Screenshot":
            return AppLocalizer.string(.fallbackScreenshotTitle, locale: locale)
        case "iPhone Video Clip":
            return AppLocalizer.string(.fallbackVideoTitle, locale: locale)
        case "Live Photo Capture":
            return AppLocalizer.string(.fallbackLivePhotoTitle, locale: locale)
        case "iPhone Photo":
            return AppLocalizer.string(.fallbackPhotoTitle, locale: locale)
        default:
            return title
        }
    }

    public func localizedSubtitle(in locale: AppLocale) -> String {
        if let demoSub = DemoLocalization.localizedMediaSubtitle(id: id, locale: locale) {
            return demoSub
        }
        if locale == .en {
            return subtitle
        }
        // Localize PhotoLibraryScanner generated subtitles dynamically across all 6 languages
        if isScreenRecording && subtitle.hasPrefix("Screen Recording · ") {
            return AppLocalizer.format(.subtitleScreenRecording, locale: locale, resolutionLabel)
        }
        if isScreenshot && subtitle.hasPrefix("PNG Screenshot · ") {
            return AppLocalizer.format(.subtitlePNGScreenshot, locale: locale, resolutionLabel)
        }
        if isVideo && subtitle.hasSuffix(" · Video") {
            return AppLocalizer.format(.subtitleVideoResolution, locale: locale, resolutionLabel)
        }
        if subtitle.contains("Soft focus") {
            let sharp = String(format: "%.1f", sharpnessScore)
            return AppLocalizer.format(.subtitleSoftFocus, locale: locale, sharp)
        }
        if isLivePhoto && subtitle.hasPrefix("Live Photo · ") {
            return AppLocalizer.format(.subtitleLivePhotoResolution, locale: locale, resolutionLabel)
        }
        if subtitle.contains("· Sharpness ") {
            return AppLocalizer.format(.subtitlePhotoResolutionSharpness, locale: locale, resolutionLabel, Int(sharpnessScore.rounded()))
        }
        return subtitle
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

    public func localizedFormattedReclaimable(in locale: AppLocale) -> String {
        ByteFormatting.string(fromByteCount: reclaimableBytes, locale: locale)
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        if title == bestShot.title {
            return bestShot.localizedTitle(in: locale)
        }
        return title
    }

    public func localizedCapturedWindowDescription(in locale: AppLocale) -> String {
        let allDates = [bestShot.createdAt] + redundantCopies.map(\.createdAt)
        let earliest = allDates.min() ?? bestShot.createdAt
        let latest = allDates.max() ?? bestShot.createdAt
        let spanSeconds = Int(abs(latest.timeIntervalSince(earliest)).rounded())
        if spanSeconds <= 60 {
            return AppLocalizer.format(.clusterWindowSeconds, locale: locale, totalShotsCount, max(1, spanSeconds))
        } else if spanSeconds < 3600 {
            return AppLocalizer.format(.clusterWindowMinutes, locale: locale, totalShotsCount, spanSeconds / 60)
        } else {
            return AppLocalizer.format(.clusterWindowDuplicates, locale: locale, totalShotsCount)
        }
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
        localizedBadgeTitle(in: .en)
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
        localizedSafetyReason(in: .en)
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

    public func localizedFormattedSize(in locale: AppLocale) -> String {
        ByteFormatting.string(fromByteCount: byteSize, locale: locale)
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

public enum ThermalLevel: String, Codable, Sendable, Equatable, CaseIterable {
    case nominal = "Nominal"
    case fair = "Warm"
    case serious = "Elevated"
    case critical = "Critical"

    public var statusDescription: String {
        localizedStatusDescription(in: .en)
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .nominal: return AppLocalizer.string(.thermalNominalTitle, locale: locale)
        case .fair: return AppLocalizer.string(.thermalFairTitle, locale: locale)
        case .serious: return AppLocalizer.string(.thermalSeriousTitle, locale: locale)
        case .critical: return AppLocalizer.string(.thermalCriticalTitle, locale: locale)
        }
    }

    public func localizedStatusDescription(in locale: AppLocale) -> String {
        switch self {
        case .nominal: return AppLocalizer.string(.thermalNominalDesc, locale: locale)
        case .fair: return AppLocalizer.string(.thermalFairDesc, locale: locale)
        case .serious: return AppLocalizer.string(.thermalSeriousDesc, locale: locale)
        case .critical: return AppLocalizer.string(.thermalCriticalDesc, locale: locale)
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
