import Combine
import Foundation

/// Supported app locales for ClearMyiPhone (auto-detected on first launch + switchable live in-app).
public enum AppLocale: String, CaseIterable, Codable, Sendable, Identifiable {
    case en = "en"
    case es = "es"
    case de = "de"
    case fr = "fr"
    case ja = "ja"
    case zhHans = "zh-Hans"

    public var id: String { rawValue }

    /// Native self-name shown in the live Language Picker.
    public var nativeDisplayName: String {
        switch self {
        case .en: return "English"
        case .es: return "Español"
        case .de: return "Deutsch"
        case .fr: return "Français"
        case .ja: return "日本語"
        case .zhHans: return "简体中文"
        }
    }

    public var foundationLocale: Locale {
        Locale(identifier: rawValue)
    }

    /// Deterministically resolves the best matching supported `AppLocale` from BCP-47 preferred language tags.
    public static func resolve(preferredLanguages: [String]) -> AppLocale {
        for rawTag in preferredLanguages {
            if let matched = matchSingleTag(rawTag) {
                return matched
            }
        }
        return .en
    }

    public static func matchSingleTag(_ rawTag: String) -> AppLocale? {
        let normalized = rawTag
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "_", with: "-")
            .lowercased()
        guard !normalized.isEmpty else { return nil }

        if normalized == "zh-hans" || normalized.hasPrefix("zh-hans-") {
            return .zhHans
        }
        if normalized.hasPrefix("zh-hant") || normalized.hasPrefix("zh-tw") || normalized.hasPrefix("zh-hk") || normalized.hasPrefix("zh-mo") {
            return nil
        }
        if normalized == "zh" || normalized.hasPrefix("zh-cn") || normalized.hasPrefix("zh-sg") {
            return .zhHans
        }

        let primary = normalized.split(separator: "-").first.map(String.init) ?? normalized
        switch primary {
        case "en": return .en
        case "es": return .es
        case "de": return .de
        case "fr": return .fr
        case "ja": return .ja
        default: return nil
        }
    }
}

/// Strongly-typed localization keys verified across all 6 supported locales with zero fallback holes.
public enum L10nKey: String, CaseIterable, Sendable {
    // Tabs
    case tabDeclutter
    case tabSimilar
    case tabFiles
    case tabShield
    case tabHealth

    // Top Header & Common Controls
    case headerSubtitleDeclutter
    case headerSubtitleSimilar
    case headerSubtitleFiles
    case headerSubtitleShield
    case headerSubtitleHealth
    case vaultButton
    case demoBadge
    case doneButton
    case cancelButton
    case selectAllButton
    case undoButton
    case protectButton
    case removeButton
    case restoreButton
    case exportButton
    case whySafePrefix
    case safeBadge
    case reviewBadge

    // Declutter Tab
    case welcomeTitle
    case welcomeBody
    case scanPhotoLibraryButton
    case tryDemoLibraryButton
    case smartDeclutterEyebrow
    case readyToReclaimSubtitle
    case scanOrbLabel
    case swipeDeclutterTitle
    case swipeDeclutterSubtitle
    case mediaOptimizerCardTitle
    case mediaOptimizerCardSubtitle
    case mediaCategoriesHeader
    case mediaCategoriesHint
    case recentlyDeletedPledgeTitle
    case recentlyDeletedPledgeBody
    case cleanSelectedButton
    case reclaimPrefix
    case selectedSuffix
    case itemsWord
    case cardsWord

    // Declutter Categories
    case catSimilarTitle
    case catSimilarSubtitle
    case catSimilarSafety
    case catScreenshotsTitle
    case catScreenshotsSubtitle
    case catScreenshotsSafety
    case catLargeVideosTitle
    case catLargeVideosSubtitle
    case catLargeVideosSafety
    case catBlurryTitle
    case catBlurrySubtitle
    case catBlurrySafety
    case catLivePhotosTitle
    case catLivePhotosSubtitle
    case catLivePhotosSafety

    // Swipe Declutter Sheet
    case stagedSavingsEyebrow
    case stageTrashButton
    case keepPhotoButton
    case deckCompleteTitle
    case deckCompleteBody
    case moveStagedToTrashButton
    case recentlyDeletedRecoverySub

    // Media Optimizer (HEVC Video + Photo Squeezer + Live -> Still)
    case mediaOptimizerTitle
    case modeVideoCompressor
    case modePhotoSqueezer
    case modeLiveToStill
    case hevcEncoderEyebrow
    case photoSqueezerEyebrow
    case stillExtractorEyebrow
    case preservesDateAndGPS
    case hevcHeroBody
    case photoSqueezerHeroBody
    case liveStillHeroBody
    case hevcPresetHeader
    case photoSqueezePresetHeader
    case moveOriginalsToggleTitle
    case moveOriginalsToggleBody
    case oversizedVideosHeader
    case noOversizedVideos
    case compressButton
    case oversizedPhotosHeader
    case noOversizedPhotos
    case squeezeButton
    case squeezeAllButton
    case squeezeImageFileButton
    case oversizedImageFilesHeader
    case heavyLivePhotosHeader
    case noHeavyLivePhotos
    case convertAllButton
    case extractButton
    case completedOptimizationsHeader
    case presetHevc1080Title
    case presetHevc1080Subtitle
    case presetHevc4KTitle
    case presetHevc4KSubtitle
    case presetPhotoLosslessHEICTitle
    case presetPhotoLosslessHEICSubtitle
    case presetPhotoCompactHEICTitle
    case presetPhotoCompactHEICSubtitle
    case presetPhotoUniversalJPEGTitle
    case presetPhotoUniversalJPEGSubtitle

    // Similar Tab
    case perceptualClustersEyebrow
    case bestKeptBadge
    case bestShotKeptBadge
    case burstGroupsSummary
    case noRedundantBurstsTitle
    case noRedundantBurstsScannedBody
    case noRedundantBurstsInitialBody
    case cleanCopiesButton
    case keepLabel

    // Files Tab
    case downloadsArchivesEyebrow
    case pickDownloadsHint
    case pickFolderButton
    case filterAllClutter
    case filterDuplicates
    case filterLargeFiles
    case filterStaleFiles
    case filterOversizedImages
    case noMatchingFilesTitle
    case noMatchingFilesBody
    case removeFilesButton
    case removeSelectedFilesAlertTitle
    case reasonExactDuplicateBadge
    case reasonExactDuplicateSafety
    case reasonLargeFileBadge
    case reasonLargeFileSafety
    case reasonStaleDownloadBadge
    case reasonStaleDownloadSafety
    case reasonOversizedImageBadge
    case reasonOversizedImageSafety

    // Shield Tab
    case shieldHeroEyebrow
    case shieldStatSpamAlerts
    case shieldStatContactMerges
    case shieldStatExifTags
    case shieldHeroBody
    case shieldPillAll
    case shieldPillCalendar
    case shieldPillContacts
    case shieldPillPrivacy
    case calendarShieldHeader
    case scanButton
    case rescanButton
    case purgeSpamEventsButton
    case calendarAccountsGuideButton
    case safariHygieneHeader
    case safariHygieneBody
    case contactsMergerHeader
    case contactsSafetyPledge
    case backupAndMergeButton
    case cleanEmptyShellsButton
    case latestVcfSnapshotLabel
    case exifScrubberHeader
    case scrubPhotoExifButton
    case scrubPdfButton
    case shareCleanButton
    case clipboardSanitizerHeader
    case cleanCopiedLinkButton
    case wipeClipboardButton

    // Health Tab, Language Switcher, System Data & Sheets
    case languageCardHeader
    case languageCardSubtitle
    case languageSystemDefault
    case storageBreakdownEyebrow
    case availableLabel
    case fullSuffix
    case usedLabel
    case iosPurgeableLabel
    case reclaimableLabel
    case whatGrewHeader
    case freeSpaceTrendLabel
    case unmaskingSystemDataHeader
    case severityHealthyBadge
    case severityStagingBadge
    case severityRunawayBadge
    case openIOSSettingsButton
    case scopeCleanableInApp
    case scopeRequiresIOSSettings
    case showAllSystemDataBuckets
    case showFewerBuckets
    case cleanupHistoryCardTitle
    case schedulesHeader
    case scheduledReminderTitle
    case lowStorageAlertTitle
    case shortcutsReadyTitle
    case thermalStateTitle
    case powerBudgetTitle
    case lowPowerBadge
    case fullSpeedBadge
    case cleanupHistorySheetTitle
    case exportTxtButton
    case restoreFilesButton
    case protectedVaultSheetTitle
    case syntheticDemoLibraryTitle
    case zeroNetworkTitle
    case protectedExclusionsHeader
}

/// Live observable localizer supporting automatic first-launch system detection and instant in-app switching.
@MainActor
public final class AppLocalizer: ObservableObject {
    public nonisolated static let overrideDefaultsKey = "clearmyiphone.locale_override"

    public static let shared = AppLocalizer()

    @Published public private(set) var locale: AppLocale
    @Published public private(set) var overrideLocale: AppLocale?

    private let userDefaults: UserDefaults
    private let preferredLanguagesProvider: @Sendable () -> [String]

    public init(
        userDefaults: UserDefaults = .standard,
        preferredLanguagesProvider: @escaping @Sendable () -> [String] = { Locale.preferredLanguages }
    ) {
        self.userDefaults = userDefaults
        self.preferredLanguagesProvider = preferredLanguagesProvider

        if let rawOverride = userDefaults.string(forKey: Self.overrideDefaultsKey),
           let savedLocale = AppLocale(rawValue: rawOverride) {
            self.overrideLocale = savedLocale
            self.locale = savedLocale
        } else {
            self.overrideLocale = nil
            self.locale = AppLocale.resolve(preferredLanguages: preferredLanguagesProvider())
        }
    }

    public var isUsingSystemDefault: Bool {
        overrideLocale == nil
    }

    public var detectedSystemLocale: AppLocale {
        AppLocale.resolve(preferredLanguages: preferredLanguagesProvider())
    }

    /// Sets an explicit language override or `nil` to follow System Default, persisting to `UserDefaults`.
    public func setOverride(_ newOverride: AppLocale?) {
        if let newOverride {
            userDefaults.set(newOverride.rawValue, forKey: Self.overrideDefaultsKey)
            overrideLocale = newOverride
            locale = newOverride
        } else {
            userDefaults.removeObject(forKey: Self.overrideDefaultsKey)
            overrideLocale = nil
            locale = detectedSystemLocale
        }
    }

    public func refreshSystemLocaleIfNeeded() {
        guard overrideLocale == nil else { return }
        let resolved = detectedSystemLocale
        if locale != resolved {
            locale = resolved
        }
    }

    public func t(_ key: L10nKey) -> String {
        Self.string(key, locale: locale)
    }

    public nonisolated static func hasExplicitTranslation(for key: L10nKey, locale: AppLocale) -> Bool {
        guard let value = translationTable[locale]?[key] else { return false }
        return !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public nonisolated static func string(_ key: L10nKey, locale: AppLocale) -> String {
        if let localized = translationTable[locale]?[key], !localized.isEmpty {
            return localized
        }
        return translationTable[.en]?[key] ?? key.rawValue
    }

    // MARK: - Complete 6-Language Nonisolated Translation Table

    public nonisolated static let translationTable: [AppLocale: [L10nKey: String]] = [
        .en: englishTable,
        .es: spanishTable,
        .de: germanTable,
        .fr: frenchTable,
        .ja: japaneseTable,
        .zhHans: simplifiedChineseTable
    ]

    private nonisolated static let englishTable: [L10nKey: String] = [
        .tabDeclutter: "Declutter",
        .tabSimilar: "Similar",
        .tabFiles: "Files",
        .tabShield: "Shield",
        .tabHealth: "Health",

        .headerSubtitleDeclutter: "100% On-Device Photo & Media Care",
        .headerSubtitleSimilar: "64-Bit Perceptual dHash & Sharpness Ranking",
        .headerSubtitleFiles: "On My iPhone · Downloads & SHA-256 Deduplicator",
        .headerSubtitleShield: "Calendar Shield, Contacts .vcf Merger & EXIF Hygiene",
        .headerSubtitleHealth: "System Data Explainer, Trends & Smart Schedules",
        .vaultButton: "Vault",
        .demoBadge: "DEMO",
        .doneButton: "Done",
        .cancelButton: "Cancel",
        .selectAllButton: "Select All",
        .undoButton: "Undo",
        .protectButton: "Protect",
        .removeButton: "Remove",
        .restoreButton: "Restore",
        .exportButton: "Export",
        .whySafePrefix: "Why safe:",
        .safeBadge: "Safe",
        .reviewBadge: "Review",

        .welcomeTitle: "Declutter Your iPhone Locally",
        .welcomeBody: "Finds similar bursts, blurry shots, forgotten screenshots, and oversized 4K clips right on this iPhone. Nothing is ever uploaded.",
        .scanPhotoLibraryButton: "Scan My Photo Library",
        .tryDemoLibraryButton: "Try Demo Library",
        .smartDeclutterEyebrow: "SMART DECLUTTER",
        .readyToReclaimSubtitle: "ready to reclaim across 5 categories",
        .scanOrbLabel: "Scan",
        .swipeDeclutterTitle: "Swipe Declutter",
        .swipeDeclutterSubtitle: "Fast left/right card deck with 1-tap Undo",
        .mediaOptimizerCardTitle: "Video, Photos & Live",
        .mediaOptimizerCardSubtitle: "Compress 4K HEVC, squeeze > 4 MB photos & extract stills",
        .mediaCategoriesHeader: "Media Categories",
        .mediaCategoriesHint: "Tap card to inspect · Check to queue",
        .recentlyDeletedPledgeTitle: "30-Day iOS Recently Deleted Safety Net",
        .recentlyDeletedPledgeBody: "Every cleaned photo or video goes through Apple’s native confirmation sheet into Recently Deleted.",
        .cleanSelectedButton: "Clean Selected",
        .reclaimPrefix: "Reclaim",
        .selectedSuffix: "selected",
        .itemsWord: "items",
        .cardsWord: "cards",

        .catSimilarTitle: "Similar & Bursts",
        .catSimilarSubtitle: "Keeps sharpest shot, flags redundant burst copies",
        .catSimilarSafety: "Highest-sharpness Best Shot stays unselected; removed copies stay recoverable in iOS Photos → Recently Deleted for 30 days.",
        .catScreenshotsTitle: "Screenshots & Recordings",
        .catScreenshotsSubtitle: "Old screen captures & high-bitrate recordings",
        .catScreenshotsSafety: "Only flags screen captures and screen recordings; every removed item stays recoverable in iOS Photos → Recently Deleted for 30 days.",
        .catLargeVideosTitle: "Oversized 4K Videos",
        .catLargeVideosSubtitle: "4K60, ProRes & slow-mo clips ranked largest-first",
        .catLargeVideosSafety: "Opt-in review only — never auto-selected; compress via HEVC to keep the full clip or recover from Recently Deleted for 30 days.",
        .catBlurryTitle: "Blurry & Accidental",
        .catBlurrySubtitle: "Low edge-sharpness & pocket-blur captures",
        .catBlurrySafety: "Opt-in review only — flags low edge-sharpness captures while keeping every item recoverable in Recently Deleted for 30 days.",
        .catLivePhotosTitle: "Heavy Live Photos",
        .catLivePhotosSubtitle: "Paired motion-video frames occupying extra space",
        .catLivePhotosSafety: "Opt-in review only — extract a full-resolution crisp still first or recover the original Live Photo for 30 days.",

        .stagedSavingsEyebrow: "STAGED SAVINGS",
        .stageTrashButton: "Stage Trash",
        .keepPhotoButton: "Keep Photo",
        .deckCompleteTitle: "Deck Complete!",
        .deckCompleteBody: "Switch filter pills above or tap Undo to revisit your last swipe decision.",
        .moveStagedToTrashButton: "Move Staged to Trash",
        .recentlyDeletedRecoverySub: "30-day iOS Recently Deleted recovery",

        .mediaOptimizerTitle: "Media Optimizer",
        .modeVideoCompressor: "HEVC Video",
        .modePhotoSqueezer: "Photo Squeezer",
        .modeLiveToStill: "Live → Still",
        .hevcEncoderEyebrow: "HARDWARE HEVC ENCODER",
        .photoSqueezerEyebrow: "IMAGEIO PHOTO & FILE SQUEEZER",
        .stillExtractorEyebrow: "FULL-RES STILL EXTRACTOR",
        .preservesDateAndGPS: "Preserves Date & GPS",
        .hevcHeroBody: "Re-encodes heavy 4K60/ProRes clips locally on Apple Silicon without uploading a single frame.",
        .photoSqueezerHeroBody: "Squeezes > 4 MB uncompressed PNG, TIFF, BMP, HEIC & JPEG photos, screenshots, and On My iPhone image files via ImageIO while preserving full resolution.",
        .liveStillHeroBody: "Extracts the crisp full-resolution still photo via PHAssetResourceManager and queues heavy motion loops for Recently Deleted.",
        .hevcPresetHeader: "HEVC Compression Preset",
        .photoSqueezePresetHeader: "ImageIO Photo Squeeze Preset",
        .moveOriginalsToggleTitle: "Move Oversized Originals to Recently Deleted / Quarantine",
        .moveOriginalsToggleBody: "Photos stay recoverable for 30 days in iOS Recently Deleted; files stay 1-tap restorable in Quarantine.",
        .oversizedVideosHeader: "Oversized Videos",
        .noOversizedVideos: "No oversized videos pending compression.",
        .compressButton: "Compress",
        .oversizedPhotosHeader: "Oversized Photos & Screenshots (> 4 MB)",
        .noOversizedPhotos: "No oversized > 4 MB photos pending compression.",
        .squeezeButton: "Squeeze",
        .squeezeAllButton: "Squeeze All",
        .squeezeImageFileButton: "Squeeze On My iPhone Image…",
        .oversizedImageFilesHeader: "On My iPhone Oversized Images",
        .heavyLivePhotosHeader: "Heavy Live Photos",
        .noHeavyLivePhotos: "No heavy Live Photos remaining.",
        .convertAllButton: "Convert All",
        .extractButton: "Extract",
        .completedOptimizationsHeader: "Completed Optimizations",
        .presetHevc1080Title: "1080p HEVC Balanced",
        .presetHevc1080Subtitle: "Hardware H.265 1080p · Best savings (60–78% smaller)",
        .presetHevc4KTitle: "4K HEVC High Efficiency",
        .presetHevc4KSubtitle: "Hardware H.265 4K · Preserves full UHD detail (48–62% smaller)",
        .presetPhotoLosslessHEICTitle: "Visually Lossless HEIC",
        .presetPhotoLosslessHEICSubtitle: "ImageIO HEIC q0.86 · Full pixels, 55–85% smaller than PNG/TIFF",
        .presetPhotoCompactHEICTitle: "Compact High-Efficiency HEIC",
        .presetPhotoCompactHEICSubtitle: "ImageIO HEIC q0.74 · Maximum storage savings (65–90% smaller)",
        .presetPhotoUniversalJPEGTitle: "Universal Compatible JPEG",
        .presetPhotoUniversalJPEGSubtitle: "ImageIO JPEG q0.82 · Preserves full dimensions everywhere",

        .perceptualClustersEyebrow: "PERCEPTUAL CLUSTERS",
        .bestKeptBadge: "Best Kept",
        .bestShotKeptBadge: "Best Shot · Kept",
        .burstGroupsSummary: "burst groups · Best Shot always kept untouched",
        .noRedundantBurstsTitle: "No Redundant Bursts Detected",
        .noRedundantBurstsScannedBody: "Every photo in your library has a distinct perceptual signature.",
        .noRedundantBurstsInitialBody: "Run a Smart Scan or load the Demo Library to inspect side-by-side Best Shot comparisons.",
        .cleanCopiesButton: "Clean Copies",
        .keepLabel: "Keep",

        .downloadsArchivesEyebrow: "DOWNLOADS & ARCHIVES",
        .pickDownloadsHint: "Pick Downloads or any On My iPhone folder",
        .pickFolderButton: "Pick Folder",
        .filterAllClutter: "All Clutter",
        .filterDuplicates: "SHA-256 Duplicates",
        .filterLargeFiles: "Large >= 25 MB",
        .filterStaleFiles: "Stale >= 60d",
        .filterOversizedImages: "Images > 4 MB",
        .noMatchingFilesTitle: "No Matching File Clutter",
        .noMatchingFilesBody: "Tap Pick Folder to grant security-scoped access to On My iPhone → Downloads, or try the Demo Library.",
        .removeFilesButton: "Remove Files",
        .removeSelectedFilesAlertTitle: "Remove Selected Files?",
        .reasonExactDuplicateBadge: "Exact SHA-256 Duplicate",
        .reasonExactDuplicateSafety: "Verified byte-identical via full streaming SHA-256 hash; the earliest original file is kept untouched and removals are quarantined for 1-tap restore.",
        .reasonLargeFileBadge: "Large >= 25 MB",
        .reasonLargeFileSafety: "Opt-in review only — never auto-selected; moved into ClearMyiPhone's local Recovery Quarantine first for 1-tap restore.",
        .reasonStaleDownloadBadge: "Stale >= 60 Days",
        .reasonStaleDownloadSafety: "Opt-in review only for downloads untouched >= 60 days; quarantined locally for 1-tap restore before permanent removal.",
        .reasonOversizedImageBadge: "Oversized Image > 4 MB",
        .reasonOversizedImageSafety: "Opt-in review only — squeeze via ImageIO to HEIC/JPEG while quarantining the uncompressed original locally for 1-tap restore.",

        .shieldHeroEyebrow: "ON-DEVICE PRIVACY & HYGIENE SHIELD",
        .shieldStatSpamAlerts: "Spam Alerts",
        .shieldStatContactMerges: "Contact Merges",
        .shieldStatExifTags: "EXIF Tags",
        .shieldHeroBody: "Audits rogue calendar invitations, backs up .vcf snapshots before merging duplicate contacts, and strips GPS/EXIF & tracking URLs locally.",
        .shieldPillAll: "All Shield",
        .shieldPillCalendar: "Calendar & Web",
        .shieldPillContacts: "Contacts + .vcf",
        .shieldPillPrivacy: "EXIF & Links",
        .calendarShieldHeader: "Calendar Spam & Phishing Shield",
        .scanButton: "Scan",
        .rescanButton: "Rescan",
        .purgeSpamEventsButton: "Purge Spam Events",
        .calendarAccountsGuideButton: "Calendar Accounts Guide",
        .safariHygieneHeader: "Safari Web Push & Website Data Hygiene",
        .safariHygieneBody: "Stop rogue Home Screen Web Push notifications and reclaim gigabytes of cached Safari site storage.",
        .contactsMergerHeader: "Smart Contacts Merger",
        .contactsSafetyPledge: "Mandatory Safety: Auto-saves timestamped .vcf backup before any merge or delete.",
        .backupAndMergeButton: "Backup & Merge",
        .cleanEmptyShellsButton: "Clean Empty Shells",
        .latestVcfSnapshotLabel: "Latest .vcf Recovery Snapshot",
        .exifScrubberHeader: "EXIF / GPS Scrubber & Link Sanitizer",
        .scrubPhotoExifButton: "Scrub Photo EXIF",
        .scrubPdfButton: "Scrub PDF",
        .shareCleanButton: "Share Clean",
        .clipboardSanitizerHeader: "Clipboard Tracking-Link Sanitizer",
        .cleanCopiedLinkButton: "Clean Copied Link",
        .wipeClipboardButton: "Wipe Clipboard",

        .languageCardHeader: "App Language",
        .languageCardSubtitle: "Instant live UI refresh · Auto-detects iPhone language on first launch",
        .languageSystemDefault: "System Default",
        .storageBreakdownEyebrow: "IPHONE STORAGE BREAKDOWN",
        .availableLabel: "available",
        .fullSuffix: "Full",
        .usedLabel: "Used",
        .iosPurgeableLabel: "iOS Purgeable",
        .reclaimableLabel: "Reclaimable",
        .whatGrewHeader: "What Grew Since Last Scan",
        .freeSpaceTrendLabel: "Free Space Trend",
        .unmaskingSystemDataHeader: "Unmasking iOS “System Data”",
        .severityHealthyBadge: "Normal Footprint",
        .severityStagingBadge: "Heavy Staging Cache",
        .severityRunawayBadge: "System Data Bloat Detected",
        .openIOSSettingsButton: "Open iOS Settings",
        .scopeCleanableInApp: "Cleanable in App",
        .scopeRequiresIOSSettings: "Requires iOS Settings",
        .showAllSystemDataBuckets: "Show All 6 System Data Buckets",
        .showFewerBuckets: "Show Fewer Buckets",
        .cleanupHistoryCardTitle: "Cleanup History, Recovery & Log (.txt)",
        .schedulesHeader: "Scan Reminders, Low-Storage Alerts & Shortcuts",
        .scheduledReminderTitle: "Scheduled Scan Reminder (Never deletes unattended)",
        .lowStorageAlertTitle: "Low-Storage Alert Threshold",
        .shortcutsReadyTitle: "Apple Shortcuts, Action Button & Back Tap Ready",
        .thermalStateTitle: "Thermal State",
        .powerBudgetTitle: "Power Budget",
        .lowPowerBadge: "Low Power",
        .fullSpeedBadge: "Full Speed",
        .cleanupHistorySheetTitle: "Cleanup History & Recovery",
        .exportTxtButton: "Export .txt",
        .restoreFilesButton: "Restore Files",
        .protectedVaultSheetTitle: "Protected Vault & Mode",
        .syntheticDemoLibraryTitle: "Synthetic Demo Library",
        .zeroNetworkTitle: "Zero Network · 100% On-Device",
        .protectedExclusionsHeader: "Protected Exclusions"
    ]

    private nonisolated static let spanishTable: [L10nKey: String] = [
        .tabDeclutter: "Limpiar",
        .tabSimilar: "Similares",
        .tabFiles: "Archivos",
        .tabShield: "Escudo",
        .tabHealth: "Salud",

        .headerSubtitleDeclutter: "Cuidado de fotos y medios 100% en el dispositivo",
        .headerSubtitleSimilar: "dHash perceptual de 64 bits y nitidez",
        .headerSubtitleFiles: "En mi iPhone · Descargas y deduplicador SHA-256",
        .headerSubtitleShield: "Escudo de calendario, fusión .vcf y limpieza EXIF",
        .headerSubtitleHealth: "Datos del sistema, tendencias y recordatorios",
        .vaultButton: "Bóveda",
        .demoBadge: "DEMO",
        .doneButton: "Listo",
        .cancelButton: "Cancelar",
        .selectAllButton: "Seleccionar todo",
        .undoButton: "Deshacer",
        .protectButton: "Proteger",
        .removeButton: "Eliminar",
        .restoreButton: "Restaurar",
        .exportButton: "Exportar",
        .whySafePrefix: "Por qué es seguro:",
        .safeBadge: "Seguro",
        .reviewBadge: "Revisar",

        .welcomeTitle: "Limpia tu iPhone localmente",
        .welcomeBody: "Detecta ráfagas similares, fotos borrosas, capturas olvidadas y videos 4K pesados directamente en tu iPhone. Nada se sube a la nube.",
        .scanPhotoLibraryButton: "Escanear mi fototeca",
        .tryDemoLibraryButton: "Probar biblioteca demo",
        .smartDeclutterEyebrow: "LIMPIEZA INTELIGENTE",
        .readyToReclaimSubtitle: "listos para recuperar en 5 categorías",
        .scanOrbLabel: "Escanear",
        .swipeDeclutterTitle: "Limpieza por gestos",
        .swipeDeclutterSubtitle: "Tarjetas rápidas izquierda/derecha con Deshacer",
        .mediaOptimizerCardTitle: "Video, Fotos y Live",
        .mediaOptimizerCardSubtitle: "Comprime 4K HEVC, reduce fotos > 4 MB y extrae fijas",
        .mediaCategoriesHeader: "Categorías multimedia",
        .mediaCategoriesHint: "Toca para inspeccionar · Marca para limpiar",
        .recentlyDeletedPledgeTitle: "Red de seguridad Eliminado de iOS (30 días)",
        .recentlyDeletedPledgeBody: "Cada foto o video limpiado pasa por la confirmación nativa de Apple hacia Eliminado.",
        .cleanSelectedButton: "Limpiar selección",
        .reclaimPrefix: "Recuperar",
        .selectedSuffix: "seleccionados",
        .itemsWord: "elementos",
        .cardsWord: "tarjetas",

        .catSimilarTitle: "Similares y ráfagas",
        .catSimilarSubtitle: "Conserva la toma más nítida y marca copias redundantes",
        .catSimilarSafety: "La mejor toma permanece sin marcar; las copias eliminadas se pueden recuperar en Fotos → Eliminado durante 30 días.",
        .catScreenshotsTitle: "Capturas y grabaciones",
        .catScreenshotsSubtitle: "Capturas de pantalla antiguas y grabaciones pesadas",
        .catScreenshotsSafety: "Solo marca capturas y grabaciones de pantalla; recuperables en Fotos → Eliminado durante 30 días.",
        .catLargeVideosTitle: "Videos 4K pesados",
        .catLargeVideosSubtitle: "Clips 4K60, ProRes y cámara lenta de mayor a menor",
        .catLargeVideosSafety: "Revisión opcional — nunca se autoselecciona; comprime con HEVC o recupera desde Eliminado durante 30 días.",
        .catBlurryTitle: "Borrosas y accidentales",
        .catBlurrySubtitle: "Capturas desenfocadas o tomadas por error",
        .catBlurrySafety: "Revisión opcional — detecta baja nitidez manteniendo recuperación en Eliminado durante 30 días.",
        .catLivePhotosTitle: "Live Photos pesadas",
        .catLivePhotosSubtitle: "Clips de movimiento asociados que ocupan espacio extra",
        .catLivePhotosSafety: "Revisión opcional — extrae una foto fija nítida o recupera la Live Photo original durante 30 días.",

        .stagedSavingsEyebrow: "AHORRO EN COLA",
        .stageTrashButton: "Enviar a cola",
        .keepPhotoButton: "Conservar foto",
        .deckCompleteTitle: "¡Mazo completado!",
        .deckCompleteBody: "Cambia de filtro arriba o toca Deshacer para revisar tu última decisión.",
        .moveStagedToTrashButton: "Mover cola a Eliminado",
        .recentlyDeletedRecoverySub: "Recuperación de 30 días en Eliminado de iOS",

        .mediaOptimizerTitle: "Optimizador multimedia",
        .modeVideoCompressor: "Video HEVC",
        .modePhotoSqueezer: "Reducir fotos",
        .modeLiveToStill: "Live → Fija",
        .hevcEncoderEyebrow: "CODIFICADOR HEVC POR HARDWARE",
        .photoSqueezerEyebrow: "COMPRESOR IMAGEIO DE FOTOS Y ARCHIVOS",
        .stillExtractorEyebrow: "EXTRACTOR DE FOTO FIJA",
        .preservesDateAndGPS: "Conserva fecha y GPS",
        .hevcHeroBody: "Recodifica clips 4K60/ProRes localmente en Apple Silicon sin subir ni un solo fotograma.",
        .photoSqueezerHeroBody: "Comprime fotos, capturas e imágenes > 4 MB (PNG, TIFF, BMP, HEIC y JPEG) mediante ImageIO conservando la resolución completa.",
        .liveStillHeroBody: "Extrae la foto fija en máxima resolución y envía el video de movimiento a Eliminado.",
        .hevcPresetHeader: "Ajuste de compresión HEVC",
        .photoSqueezePresetHeader: "Ajuste ImageIO para fotos",
        .moveOriginalsToggleTitle: "Mover originales pesados a Eliminado / Cuarentena",
        .moveOriginalsToggleBody: "Las fotos son recuperables 30 días en Eliminado; los archivos se restauran con 1 toque desde Cuarentena.",
        .oversizedVideosHeader: "Videos pesados",
        .noOversizedVideos: "No hay videos pesados pendientes de compresión.",
        .compressButton: "Comprimir",
        .oversizedPhotosHeader: "Fotos y capturas pesadas (> 4 MB)",
        .noOversizedPhotos: "No hay fotos > 4 MB pendientes de compresión.",
        .squeezeButton: "Reducir",
        .squeezeAllButton: "Reducir todas",
        .squeezeImageFileButton: "Reducir imagen en En mi iPhone…",
        .oversizedImageFilesHeader: "Imágenes pesadas en En mi iPhone",
        .heavyLivePhotosHeader: "Live Photos pesadas",
        .noHeavyLivePhotos: "No quedan Live Photos pesadas.",
        .convertAllButton: "Convertir todas",
        .extractButton: "Extraer",
        .completedOptimizationsHeader: "Optimizaciones completadas",
        .presetHevc1080Title: "1080p HEVC Equilibrado",
        .presetHevc1080Subtitle: "Hardware H.265 1080p · Mayor ahorro (60–78% menor)",
        .presetHevc4KTitle: "4K HEVC Alta eficiencia",
        .presetHevc4KSubtitle: "Hardware H.265 4K · Detalle UHD completo (48–62% menor)",
        .presetPhotoLosslessHEICTitle: "HEIC sin pérdida visual",
        .presetPhotoLosslessHEICSubtitle: "ImageIO HEIC q0.86 · Píxeles intactos, 55–85% menor que PNG/TIFF",
        .presetPhotoCompactHEICTitle: "HEIC compacto de alta eficiencia",
        .presetPhotoCompactHEICSubtitle: "ImageIO HEIC q0.74 · Máximo ahorro de espacio (65–90% menor)",
        .presetPhotoUniversalJPEGTitle: "JPEG universal compatible",
        .presetPhotoUniversalJPEGSubtitle: "ImageIO JPEG q0.82 · Conserva dimensiones completas",

        .perceptualClustersEyebrow: "GRUPOS PERCEPTUALES",
        .bestKeptBadge: "Mejor conservada",
        .bestShotKeptBadge: "Mejor toma · Conservada",
        .burstGroupsSummary: "grupos de ráfaga · La mejor toma siempre intacta",
        .noRedundantBurstsTitle: "Sin ráfagas redundantes",
        .noRedundantBurstsScannedBody: "Cada foto de tu fototeca tiene una firma perceptual única.",
        .noRedundantBurstsInitialBody: "Ejecuta un escaneo inteligente o carga la biblioteca demo para comparar las mejores tomas.",
        .cleanCopiesButton: "Limpiar copias",
        .keepLabel: "Conservar",

        .downloadsArchivesEyebrow: "DESCARGAS Y ARCHIVOS",
        .pickDownloadsHint: "Elige Descargas o cualquier carpeta de En mi iPhone",
        .pickFolderButton: "Elegir carpeta",
        .filterAllClutter: "Todo",
        .filterDuplicates: "Duplicados SHA-256",
        .filterLargeFiles: "Grandes >= 25 MB",
        .filterStaleFiles: "Antiguos >= 60d",
        .filterOversizedImages: "Imágenes > 4 MB",
        .noMatchingFilesTitle: "Sin archivos innecesarios",
        .noMatchingFilesBody: "Toca Elegir carpeta para analizar En mi iPhone → Descargas o prueba la biblioteca demo.",
        .removeFilesButton: "Quitar archivos",
        .removeSelectedFilesAlertTitle: "¿Quitar archivos seleccionados?",
        .reasonExactDuplicateBadge: "Duplicado exacto SHA-256",
        .reasonExactDuplicateSafety: "Idéntico byte a byte por hash SHA-256; el original más antiguo se conserva y las copias van a cuarentena con restauración en 1 toque.",
        .reasonLargeFileBadge: "Grande >= 25 MB",
        .reasonLargeFileSafety: "Revisión opcional — se mueve a la cuarentena local para restaurar en 1 toque.",
        .reasonStaleDownloadBadge: "Antiguo >= 60 días",
        .reasonStaleDownloadSafety: "Revisión opcional para descargas sin uso >= 60 días; en cuarentena local para restaurar en 1 toque.",
        .reasonOversizedImageBadge: "Imagen pesada > 4 MB",
        .reasonOversizedImageSafety: "Revisión opcional — comprime con ImageIO a HEIC/JPEG guardando el original en cuarentena para restaurar en 1 toque.",

        .shieldHeroEyebrow: "ESCUDO DE PRIVACIDAD E HIGIENE LOCAL",
        .shieldStatSpamAlerts: "Alertas spam",
        .shieldStatContactMerges: "Fusiones",
        .shieldStatExifTags: "Etiquetas EXIF",
        .shieldHeroBody: "Detecta invitaciones spam de calendario, guarda copias .vcf antes de fusionar contactos y limpia GPS/EXIF y enlaces con rastreo.",
        .shieldPillAll: "Todo",
        .shieldPillCalendar: "Calendario y Web",
        .shieldPillContacts: "Contactos + .vcf",
        .shieldPillPrivacy: "EXIF y enlaces",
        .calendarShieldHeader: "Escudo contra spam de calendario",
        .scanButton: "Escanear",
        .rescanButton: "Reescanear",
        .purgeSpamEventsButton: "Purgar eventos spam",
        .calendarAccountsGuideButton: "Guía de cuentas",
        .safariHygieneHeader: "Higiene de notificaciones y datos de Safari",
        .safariHygieneBody: "Detén notificaciones web molestas y recupera gigabytes de caché de sitios en Safari.",
        .contactsMergerHeader: "Fusión inteligente de contactos",
        .contactsSafetyPledge: "Seguridad obligatoria: guarda copia .vcf antes de cualquier fusión o borrado.",
        .backupAndMergeButton: "Respaldar y fusionar",
        .cleanEmptyShellsButton: "Limpiar fichas vacías",
        .latestVcfSnapshotLabel: "Último respaldo .vcf de recuperación",
        .exifScrubberHeader: "Limpiador EXIF / GPS y enlaces",
        .scrubPhotoExifButton: "Limpiar EXIF de foto",
        .scrubPdfButton: "Limpiar PDF",
        .shareCleanButton: "Compartir limpio",
        .clipboardSanitizerHeader: "Limpiador de enlaces del portapapeles",
        .cleanCopiedLinkButton: "Limpiar enlace copiado",
        .wipeClipboardButton: "Vaciar portapapeles",

        .languageCardHeader: "Idioma de la app",
        .languageCardSubtitle: "Actualización instantánea · Detecta el idioma del iPhone al iniciar",
        .languageSystemDefault: "Predeterminado del sistema",
        .storageBreakdownEyebrow: "DESGLOSE DE ALMACENAMIENTO DEL IPHONE",
        .availableLabel: "disponibles",
        .fullSuffix: "ocupado",
        .usedLabel: "Usado",
        .iosPurgeableLabel: "Purgable iOS",
        .reclaimableLabel: "Recuperable",
        .whatGrewHeader: "Qué creció desde el último escaneo",
        .freeSpaceTrendLabel: "Tendencia de espacio libre",
        .unmaskingSystemDataHeader: "Desglosando «Datos del sistema» de iOS",
        .severityHealthyBadge: "Uso normal",
        .severityStagingBadge: "Caché temporal alta",
        .severityRunawayBadge: "Exceso de Datos del sistema",
        .openIOSSettingsButton: "Abrir Ajustes de iOS",
        .scopeCleanableInApp: "Limpiable en la app",
        .scopeRequiresIOSSettings: "Requiere Ajustes de iOS",
        .showAllSystemDataBuckets: "Mostrar los 6 componentes de Datos del sistema",
        .showFewerBuckets: "Mostrar menos componentes",
        .cleanupHistoryCardTitle: "Historial de limpieza, recuperación y registro (.txt)",
        .schedulesHeader: "Recordatorios, alertas de espacio y Atajos",
        .scheduledReminderTitle: "Recordatorio programado (nunca borra sin permiso)",
        .lowStorageAlertTitle: "Umbral de alerta de poco espacio",
        .shortcutsReadyTitle: "Listo para Atajos de Apple y Botón de acción",
        .thermalStateTitle: "Estado térmico",
        .powerBudgetTitle: "Consumo y energía",
        .lowPowerBadge: "Bajo consumo",
        .fullSpeedBadge: "Máxima velocidad",
        .cleanupHistorySheetTitle: "Historial y recuperación",
        .exportTxtButton: "Exportar .txt",
        .restoreFilesButton: "Restaurar archivos",
        .protectedVaultSheetTitle: "Bóveda protegida y modo",
        .syntheticDemoLibraryTitle: "Biblioteca demo sintética",
        .zeroNetworkTitle: "Cero red · 100% en el dispositivo",
        .protectedExclusionsHeader: "Exclusiones protegidas"
    ]

    private nonisolated static let germanTable: [L10nKey: String] = [
        .tabDeclutter: "Aufräumen",
        .tabSimilar: "Ähnlich",
        .tabFiles: "Dateien",
        .tabShield: "Schutz",
        .tabHealth: "Zustand",

        .headerSubtitleDeclutter: "100 % lokale Foto- & Medienpflege auf dem Gerät",
        .headerSubtitleSimilar: "64-Bit-Perceptual-dHash & Schärfe-Ranking",
        .headerSubtitleFiles: "Auf meinem iPhone · Downloads & SHA-256-Deduplizierung",
        .headerSubtitleShield: "Kalenderschutz, Kontakte-.vcf-Merge & EXIF-Hygiene",
        .headerSubtitleHealth: "Systemdaten-Erklärer, Trends & Zeitpläne",
        .vaultButton: "Tresor",
        .demoBadge: "DEMO",
        .doneButton: "Fertig",
        .cancelButton: "Abbrechen",
        .selectAllButton: "Alle auswählen",
        .undoButton: "Rückgängig",
        .protectButton: "Schützen",
        .removeButton: "Entfernen",
        .restoreButton: "Wiederherstellen",
        .exportButton: "Exportieren",
        .whySafePrefix: "Warum sicher:",
        .safeBadge: "Sicher",
        .reviewBadge: "Prüfen",

        .welcomeTitle: "iPhone lokal aufräumen",
        .welcomeBody: "Findet ähnliche Serienbilder, unscharfe Aufnahmen, alte Bildschirmfotos und große 4K-Videos direkt auf diesem iPhone. Nichts wird hochgeladen.",
        .scanPhotoLibraryButton: "Fotomediathek scannen",
        .tryDemoLibraryButton: "Demo-Mediathek testen",
        .smartDeclutterEyebrow: "INTELLIGENTES AUFRÄUMEN",
        .readyToReclaimSubtitle: "in 5 Kategorien freigebbar",
        .scanOrbLabel: "Scannen",
        .swipeDeclutterTitle: "Swipe-Aufräumen",
        .swipeDeclutterSubtitle: "Schnelles Links/Rechts-Kartendeck mit Rückgängig",
        .mediaOptimizerCardTitle: "Video, Fotos & Live",
        .mediaOptimizerCardSubtitle: "4K-HEVC komprimieren, Fotos > 4 MB verkleinern & Standbilder",
        .mediaCategoriesHeader: "Medienkategorien",
        .mediaCategoriesHint: "Karte tippen zum Prüfen · Anhaken zum Auswählen",
        .recentlyDeletedPledgeTitle: "30-Tage-Sicherheitsnetz „Zuletzt gelöscht“",
        .recentlyDeletedPledgeBody: "Jedes bereinigte Foto oder Video wird über Apples Bestätigungsdialog in „Zuletzt gelöscht“ verschoben.",
        .cleanSelectedButton: "Auswahl bereinigen",
        .reclaimPrefix: "Freigeben:",
        .selectedSuffix: "ausgewählt",
        .itemsWord: "Elemente",
        .cardsWord: "Karten",

        .catSimilarTitle: "Ähnliche & Serienbilder",
        .catSimilarSubtitle: "Behält das schärfste Foto, markiert redundante Kopien",
        .catSimilarSafety: "Der schärfste Treffer bleibt abgewählt; entfernte Kopien bleiben 30 Tage in Fotos → Zuletzt gelöscht wiederherstellbar.",
        .catScreenshotsTitle: "Bildschirmfotos & Aufnahmen",
        .catScreenshotsSubtitle: "Alte Screenshots und große Bildschirmaufnahmen",
        .catScreenshotsSafety: "Markiert nur Screenshots und Bildschirmaufnahmen; 30 Tage in Fotos → Zuletzt gelöscht wiederherstellbar.",
        .catLargeVideosTitle: "Große 4K-Videos",
        .catLargeVideosSubtitle: "4K60-, ProRes- & Zeitlupen-Clips nach Größe sortiert",
        .catLargeVideosSafety: "Nur manuelle Prüfung — nie vorausgewählt; per HEVC komprimieren oder 30 Tage aus Zuletzt gelöscht wiederherstellen.",
        .catBlurryTitle: "Unscharf & Versehentlich",
        .catBlurrySubtitle: "Aufnahmen mit geringer Kantenschärfe",
        .catBlurrySafety: "Nur manuelle Prüfung — erkennt unscharfe Fotos bei voller 30-Tage-Wiederherstellung.",
        .catLivePhotosTitle: "Große Live Photos",
        .catLivePhotosSubtitle: "Bewegungsvideos, die zusätzlichen Speicher belegen",
        .catLivePhotosSafety: "Nur manuelle Prüfung — zuerst scharfes Standbild extrahieren oder Original 30 Tage lang wiederherstellen.",

        .stagedSavingsEyebrow: "VORGEMERKTE ERSPARNIS",
        .stageTrashButton: "Vormerken",
        .keepPhotoButton: "Foto behalten",
        .deckCompleteTitle: "Stapel erledigt!",
        .deckCompleteBody: "Wechsle oben den Filter oder tippe auf Rückgängig, um deine letzte Entscheidung zu ändern.",
        .moveStagedToTrashButton: "Vorgemerkte in Papierkorb",
        .recentlyDeletedRecoverySub: "30 Tage Wiederherstellung in iOS „Zuletzt gelöscht“",

        .mediaOptimizerTitle: "Medien-Optimierer",
        .modeVideoCompressor: "HEVC-Video",
        .modePhotoSqueezer: "Foto-Kompressor",
        .modeLiveToStill: "Live → Standbild",
        .hevcEncoderEyebrow: "HARDWARE-HEVC-ENCODER",
        .photoSqueezerEyebrow: "IMAGEIO-FOTO- & DATEI-KOMPRESSOR",
        .stillExtractorEyebrow: "VOLLAUFLÖSENDE STANDBILD-EXTRAKTION",
        .preservesDateAndGPS: "Behält Datum & GPS",
        .hevcHeroBody: "Kodiert große 4K60/ProRes-Clips lokal auf Apple Silicon neu, ohne ein einziges Bild hochzuladen.",
        .photoSqueezerHeroBody: "Komprimiert unkomprimierte Fotos, Screenshots und Bilddateien > 4 MB (PNG, TIFF, BMP, HEIC & JPEG) per ImageIO bei voller Pixelauflösung.",
        .liveStillHeroBody: "Extrahiert das scharfe Standbild in voller Auflösung und verschiebt Videoloops nach „Zuletzt gelöscht“.",
        .hevcPresetHeader: "HEVC-Kompressionsprofil",
        .photoSqueezePresetHeader: "ImageIO-Fotoprofil",
        .moveOriginalsToggleTitle: "Originale nach „Zuletzt gelöscht“ / Quarantäne verschieben",
        .moveOriginalsToggleBody: "Fotos bleiben 30 Tage in „Zuletzt gelöscht“; Dateien sind mit 1 Tipp aus der Quarantäne wiederherstellbar.",
        .oversizedVideosHeader: "Große Videos",
        .noOversizedVideos: "Keine großen Videos zur Komprimierung vorhanden.",
        .compressButton: "Komprimieren",
        .oversizedPhotosHeader: "Große Fotos & Screenshots (> 4 MB)",
        .noOversizedPhotos: "Keine Fotos > 4 MB zur Komprimierung vorhanden.",
        .squeezeButton: "Verkleinern",
        .squeezeAllButton: "Alle verkleinern",
        .squeezeImageFileButton: "Bild aus „Auf meinem iPhone“ verkleinern…",
        .oversizedImageFilesHeader: "Große Bilder auf meinem iPhone",
        .heavyLivePhotosHeader: "Große Live Photos",
        .noHeavyLivePhotos: "Keine großen Live Photos übrig.",
        .convertAllButton: "Alle umwandeln",
        .extractButton: "Extrahieren",
        .completedOptimizationsHeader: "Abgeschlossene Optimierungen",
        .presetHevc1080Title: "1080p HEVC Ausgewogen",
        .presetHevc1080Subtitle: "Hardware H.265 1080p · Beste Ersparnis (60–78 % kleiner)",
        .presetHevc4KTitle: "4K HEVC Hohe Effizienz",
        .presetHevc4KSubtitle: "Hardware H.265 4K · Volle UHD-Details (48–62 % kleiner)",
        .presetPhotoLosslessHEICTitle: "Optisch verlustfreies HEIC",
        .presetPhotoLosslessHEICSubtitle: "ImageIO HEIC q0.86 · Volle Pixel, 55–85 % kleiner als PNG/TIFF",
        .presetPhotoCompactHEICTitle: "Kompaktes Hocheffizienz-HEIC",
        .presetPhotoCompactHEICSubtitle: "ImageIO HEIC q0.74 · Maximale Speicherersparnis (65–90 % kleiner)",
        .presetPhotoUniversalJPEGTitle: "Universell kompatibles JPEG",
        .presetPhotoUniversalJPEGSubtitle: "ImageIO JPEG q0.82 · Volle Bildgröße für alle Geräte",

        .perceptualClustersEyebrow: "ÄHNLICHKEITSGRUPPEN",
        .bestKeptBadge: "Beste behalten",
        .bestShotKeptBadge: "Bester Treffer · Behalten",
        .burstGroupsSummary: "Seriengruppen · Bester Treffer bleibt unberührt",
        .noRedundantBurstsTitle: "Keine redundanten Serien gefunden",
        .noRedundantBurstsScannedBody: "Jedes Foto deiner Mediathek hat eine eindeutige Signatur.",
        .noRedundantBurstsInitialBody: "Starte einen Scan oder lade die Demo-Mediathek für den Direktvergleich.",
        .cleanCopiesButton: "Kopien bereinigen",
        .keepLabel: "Behalten",

        .downloadsArchivesEyebrow: "DOWNLOADS & ARCHIVE",
        .pickDownloadsHint: "Downloads oder einen Ordner „Auf meinem iPhone“ wählen",
        .pickFolderButton: "Ordner wählen",
        .filterAllClutter: "Alle Funde",
        .filterDuplicates: "SHA-256-Duplikate",
        .filterLargeFiles: "Groß >= 25 MB",
        .filterStaleFiles: "Alt >= 60T",
        .filterOversizedImages: "Bilder > 4 MB",
        .noMatchingFilesTitle: "Keine passenden Dateifunde",
        .noMatchingFilesBody: "Tippe auf „Ordner wählen“, um Auf meinem iPhone → Downloads zu prüfen, oder teste die Demo-Mediathek.",
        .removeFilesButton: "Dateien entfernen",
        .removeSelectedFilesAlertTitle: "Ausgewählte Dateien entfernen?",
        .reasonExactDuplicateBadge: "Exaktes SHA-256-Duplikat",
        .reasonExactDuplicateSafety: "Byte-identisch per Streaming-SHA-256 geprüft; das älteste Original bleibt erhalten, Kopien kommen zur 1-Tipp-Wiederherstellung in Quarantäne.",
        .reasonLargeFileBadge: "Groß >= 25 MB",
        .reasonLargeFileSafety: "Nur manuelle Prüfung — wird für 1-Tipp-Wiederherstellung lokal in Quarantäne verschoben.",
        .reasonStaleDownloadBadge: "Alt >= 60 Tage",
        .reasonStaleDownloadSafety: "Nur manuelle Prüfung für Downloads >= 60 Tage; lokale Quarantäne mit 1-Tipp-Wiederherstellung.",
        .reasonOversizedImageBadge: "Großes Bild > 4 MB",
        .reasonOversizedImageSafety: "Nur manuelle Prüfung — per ImageIO komprimieren, während das Original für 1-Tipp-Wiederherstellung in Quarantäne bleibt.",

        .shieldHeroEyebrow: "LOKALER DATENSCHUTZ- & HYGIENE-SCHILD",
        .shieldStatSpamAlerts: "Spam-Warnungen",
        .shieldStatContactMerges: "Kontakt-Merges",
        .shieldStatExifTags: "EXIF-Felder",
        .shieldHeroBody: "Prüft Spam-Kalendereinladungen, sichert .vcf-Snapshots vor dem Zusammenführen von Kontakten und entfernt lokal GPS/EXIF & Tracking-Links.",
        .shieldPillAll: "Gesamt",
        .shieldPillCalendar: "Kalender & Web",
        .shieldPillContacts: "Kontakte + .vcf",
        .shieldPillPrivacy: "EXIF & Links",
        .calendarShieldHeader: "Kalender-Spam- & Phishing-Schutz",
        .scanButton: "Scannen",
        .rescanButton: "Neu scannen",
        .purgeSpamEventsButton: "Spam-Termine löschen",
        .calendarAccountsGuideButton: "Kalenderkonten-Hilfe",
        .safariHygieneHeader: "Safari-Web-Push- & Website-Daten-Hygiene",
        .safariHygieneBody: "Unerwünschte Web-Push-Mitteilungen stoppen und Gigabyte an Safari-Cache freigeben.",
        .contactsMergerHeader: "Intelligente Kontaktzusammenführung",
        .contactsSafetyPledge: "Pflichtschutz: Speichert automatisch ein .vcf-Backup vor jedem Zusammenführen oder Löschen.",
        .backupAndMergeButton: "Sichern & zusammenführen",
        .cleanEmptyShellsButton: "Leere Einträge bereinigen",
        .latestVcfSnapshotLabel: "Letztes .vcf-Sicherungsarchiv",
        .exifScrubberHeader: "EXIF-/GPS-Bereiniger & Link-Sanitizer",
        .scrubPhotoExifButton: "Foto-EXIF entfernen",
        .scrubPdfButton: "PDF bereinigen",
        .shareCleanButton: "Bereinigt teilen",
        .clipboardSanitizerHeader: "Tracking-Link-Bereiniger (Zwischenablage)",
        .cleanCopiedLinkButton: "Kopierten Link säubern",
        .wipeClipboardButton: "Zwischenablage leeren",

        .languageCardHeader: "App-Sprache",
        .languageCardSubtitle: "Sofortige Live-Aktualisierung · Erkennt beim Erststart die iPhone-Sprache",
        .languageSystemDefault: "Systemstandard",
        .storageBreakdownEyebrow: "IPHONE-SPEICHERAUFTEILUNG",
        .availableLabel: "verfügbar",
        .fullSuffix: "belegt",
        .usedLabel: "Belegt",
        .iosPurgeableLabel: "iOS löschbar",
        .reclaimableLabel: "Freigebbar",
        .whatGrewHeader: "Was seit dem letzten Scan gewachsen ist",
        .freeSpaceTrendLabel: "Freier-Speicher-Verlauf",
        .unmaskingSystemDataHeader: "iOS „Systemdaten“ entschlüsselt",
        .severityHealthyBadge: "Normaler Umfang",
        .severityStagingBadge: "Hoher Staging-Cache",
        .severityRunawayBadge: "Systemdaten-Aufblähung erkannt",
        .openIOSSettingsButton: "iOS-Einstellungen öffnen",
        .scopeCleanableInApp: "In App bereinigbar",
        .scopeRequiresIOSSettings: "Über iOS-Einstellungen",
        .showAllSystemDataBuckets: "Alle 6 Systemdaten-Bereiche anzeigen",
        .showFewerBuckets: "Weniger Bereiche anzeigen",
        .cleanupHistoryCardTitle: "Bereinigungsverlauf, Wiederherstellung & Log (.txt)",
        .schedulesHeader: "Scan-Erinnerungen, Speicherwarnungen & Kurzbefehle",
        .scheduledReminderTitle: "Geplante Scan-Erinnerung (löscht nie unbeaufsichtigt)",
        .lowStorageAlertTitle: "Warnschwelle bei wenig Speicher",
        .shortcutsReadyTitle: "Bereit für Apple Kurzbefehle & Aktionstaste",
        .thermalStateTitle: "Wärmezustand",
        .powerBudgetTitle: "Energieprofil",
        .lowPowerBadge: "Stromsparmodus",
        .fullSpeedBadge: "Volle Leistung",
        .cleanupHistorySheetTitle: "Verlauf & Wiederherstellung",
        .exportTxtButton: ".txt exportieren",
        .restoreFilesButton: "Dateien wiederherstellen",
        .protectedVaultSheetTitle: "Geschützter Tresor & Modus",
        .syntheticDemoLibraryTitle: "Synthetische Demo-Mediathek",
        .zeroNetworkTitle: "Kein Netzwerk · 100 % auf dem Gerät",
        .protectedExclusionsHeader: "Geschützte Ausnahmen"
    ]

    private nonisolated static let frenchTable: [L10nKey: String] = [
        .tabDeclutter: "Nettoyer",
        .tabSimilar: "Similaires",
        .tabFiles: "Fichiers",
        .tabShield: "Bouclier",
        .tabHealth: "Santé",

        .headerSubtitleDeclutter: "Soin photo et média 100 % sur l’appareil",
        .headerSubtitleSimilar: "dHash perceptuel 64 bits et tri par netteté",
        .headerSubtitleFiles: "Sur mon iPhone · Téléchargements et déduplication SHA-256",
        .headerSubtitleShield: "Bouclier calendrier, fusion .vcf et hygiène EXIF",
        .headerSubtitleHealth: "Données système, tendances et rappels intelligents",
        .vaultButton: "Coffre",
        .demoBadge: "DÉMO",
        .doneButton: "OK",
        .cancelButton: "Annuler",
        .selectAllButton: "Tout sélectionner",
        .undoButton: "Annuler",
        .protectButton: "Protéger",
        .removeButton: "Supprimer",
        .restoreButton: "Restaurer",
        .exportButton: "Exporter",
        .whySafePrefix: "Pourquoi c’est sûr :",
        .safeBadge: "Sûr",
        .reviewBadge: "Vérifier",

        .welcomeTitle: "Nettoyez votre iPhone localement",
        .welcomeBody: "Détecte les rafales similaires, photos floues, captures oubliées et vidéos 4K volumineuses directement sur cet iPhone. Rien n’est envoyé dans le cloud.",
        .scanPhotoLibraryButton: "Analyser ma photothèque",
        .tryDemoLibraryButton: "Essayer la bibliothèque démo",
        .smartDeclutterEyebrow: "NETTOYAGE INTELLIGENT",
        .readyToReclaimSubtitle: "prêts à libérer dans 5 catégories",
        .scanOrbLabel: "Analyser",
        .swipeDeclutterTitle: "Tri par glissement",
        .swipeDeclutterSubtitle: "Cartes rapides gauche/droite avec annulation en 1 geste",
        .mediaOptimizerCardTitle: "Vidéo, Photos et Live",
        .mediaOptimizerCardSubtitle: "Compresser 4K HEVC, réduire les photos > 4 Mo et extraire",
        .mediaCategoriesHeader: "Catégories multimédias",
        .mediaCategoriesHint: "Toucher pour inspecter · Cocher pour sélectionner",
        .recentlyDeletedPledgeTitle: "Filet de sécurité Supprimés récemment (30 jours)",
        .recentlyDeletedPledgeBody: "Chaque photo ou vidéo nettoyée passe par la confirmation native d’Apple vers Supprimés récemment.",
        .cleanSelectedButton: "Nettoyer la sélection",
        .reclaimPrefix: "Libérer",
        .selectedSuffix: "sélectionnés",
        .itemsWord: "éléments",
        .cardsWord: "cartes",

        .catSimilarTitle: "Similaires et rafales",
        .catSimilarSubtitle: "Garde le cliché le plus net et signale les doublons",
        .catSimilarSafety: "Le meilleur cliché reste désélectionné ; les copies supprimées restent récupérables 30 jours dans Photos → Supprimés récemment.",
        .catScreenshotsTitle: "Captures et enregistrements",
        .catScreenshotsSubtitle: "Anciennes captures d’écran et vidéos d’écran lourdes",
        .catScreenshotsSafety: "Cible uniquement les captures et enregistrements d’écran ; récupérables pendant 30 jours dans Supprimés récemment.",
        .catLargeVideosTitle: "Vidéos 4K volumineuses",
        .catLargeVideosSubtitle: "Clips 4K60, ProRes et ralenti triés du plus lourd au plus léger",
        .catLargeVideosSafety: "Vérification manuelle — jamais présélectionné ; compressez en HEVC ou récupérez sous 30 jours.",
        .catBlurryTitle: "Floues et accidentelles",
        .catBlurrySubtitle: "Prises de vue à faible netteté ou déclenchements involontaires",
        .catBlurrySafety: "Vérification manuelle — détecte les clichés flous avec récupération pendant 30 jours.",
        .catLivePhotosTitle: "Live Photos lourdes",
        .catLivePhotosSubtitle: "Boucles vidéo associées occupant de l’espace supplémentaire",
        .catLivePhotosSafety: "Vérification manuelle — extrayez une photo fixe nette ou récupérez l’original sous 30 jours.",

        .stagedSavingsEyebrow: "GAIN EN ATTENTE",
        .stageTrashButton: "Mettre en file",
        .keepPhotoButton: "Garder la photo",
        .deckCompleteTitle: "Pile terminée !",
        .deckCompleteBody: "Changez de filtre ci-dessus ou touchez Annuler pour revoir votre dernier choix.",
        .moveStagedToTrashButton: "Envoyer la file à la corbeille",
        .recentlyDeletedRecoverySub: "Récupération sous 30 jours dans Supprimés récemment",

        .mediaOptimizerTitle: "Optimiseur multimédia",
        .modeVideoCompressor: "Vidéo HEVC",
        .modePhotoSqueezer: "Compresseur photo",
        .modeLiveToStill: "Live → Fixe",
        .hevcEncoderEyebrow: "ENCODEUR MATÉRIEL HEVC",
        .photoSqueezerEyebrow: "COMPRESSEUR PHOTO ET FICHIER IMAGEIO",
        .stillExtractorEyebrow: "EXTRACTEUR D’IMAGE FIXE PLEINE RÉSOLUTION",
        .preservesDateAndGPS: "Conserve date et GPS",
        .hevcHeroBody: "Réencode localement les vidéos 4K60/ProRes sur Apple Silicon sans téléverser la moindre image.",
        .photoSqueezerHeroBody: "Compresse les photos, captures et images > 4 Mo (PNG, TIFF, BMP, HEIC et JPEG) via ImageIO tout en préservant les dimensions exactes.",
        .liveStillHeroBody: "Extrait l’image fixe pleine résolution et place les boucles vidéo lourdes dans Supprimés récemment.",
        .hevcPresetHeader: "Préréglage de compression HEVC",
        .photoSqueezePresetHeader: "Préréglage ImageIO photo",
        .moveOriginalsToggleTitle: "Déplacer les originaux vers Supprimés récemment / Quarantaine",
        .moveOriginalsToggleBody: "Photos récupérables 30 jours ; fichiers restaurables en 1 geste depuis la Quarantaine.",
        .oversizedVideosHeader: "Vidéos volumineuses",
        .noOversizedVideos: "Aucune vidéo volumineuse en attente de compression.",
        .compressButton: "Compresser",
        .oversizedPhotosHeader: "Photos et captures volumineuses (> 4 Mo)",
        .noOversizedPhotos: "Aucune photo > 4 Mo en attente de compression.",
        .squeezeButton: "Réduire",
        .squeezeAllButton: "Tout réduire",
        .squeezeImageFileButton: "Réduire une image Sur mon iPhone…",
        .oversizedImageFilesHeader: "Images lourdes Sur mon iPhone",
        .heavyLivePhotosHeader: "Live Photos lourdes",
        .noHeavyLivePhotos: "Aucune Live Photo lourde restante.",
        .convertAllButton: "Tout convertir",
        .extractButton: "Extraire",
        .completedOptimizationsHeader: "Optimisations terminées",
        .presetHevc1080Title: "1080p HEVC Équilibré",
        .presetHevc1080Subtitle: "Matériel H.265 1080p · Gain maximal (60–78 % plus léger)",
        .presetHevc4KTitle: "4K HEVC Haute efficacité",
        .presetHevc4KSubtitle: "Matériel H.265 4K · Détails UHD préservés (48–62 % plus léger)",
        .presetPhotoLosslessHEICTitle: "HEIC sans perte visuelle",
        .presetPhotoLosslessHEICSubtitle: "ImageIO HEIC q0.86 · Pleine définition, 55–85 % plus léger que PNG/TIFF",
        .presetPhotoCompactHEICTitle: "HEIC compact haute efficacité",
        .presetPhotoCompactHEICSubtitle: "ImageIO HEIC q0.74 · Gain d’espace maximal (65–90 % plus léger)",
        .presetPhotoUniversalJPEGTitle: "JPEG universel compatible",
        .presetPhotoUniversalJPEGSubtitle: "ImageIO JPEG q0.82 · Conserve la définition complète partout",

        .perceptualClustersEyebrow: "GROUPES PERCEPTUELS",
        .bestKeptBadge: "Meilleur gardé",
        .bestShotKeptBadge: "Meilleur cliché · Gardé",
        .burstGroupsSummary: "groupes de rafales · Le meilleur cliché reste intact",
        .noRedundantBurstsTitle: "Aucune rafale redondante détectée",
        .noRedundantBurstsScannedBody: "Chaque photo de votre bibliothèque possède une signature unique.",
        .noRedundantBurstsInitialBody: "Lancez une analyse ou chargez la démo pour comparer les meilleurs clichés côte à côte.",
        .cleanCopiesButton: "Nettoyer les copies",
        .keepLabel: "Garder",

        .downloadsArchivesEyebrow: "TÉLÉCHARGEMENTS ET ARCHIVES",
        .pickDownloadsHint: "Choisissez Téléchargements ou un dossier Sur mon iPhone",
        .pickFolderButton: "Choisir un dossier",
        .filterAllClutter: "Tout",
        .filterDuplicates: "Doublons SHA-256",
        .filterLargeFiles: "Lourds >= 25 Mo",
        .filterStaleFiles: "Anciens >= 60j",
        .filterOversizedImages: "Images > 4 Mo",
        .noMatchingFilesTitle: "Aucun fichier encombrant trouvé",
        .noMatchingFilesBody: "Touchez Choisir un dossier pour analyser Sur mon iPhone → Téléchargements ou essayez la démo.",
        .removeFilesButton: "Retirer les fichiers",
        .removeSelectedFilesAlertTitle: "Retirer les fichiers sélectionnés ?",
        .reasonExactDuplicateBadge: "Doublon exact SHA-256",
        .reasonExactDuplicateSafety: "Identique octet par octet via SHA-256 ; l’original le plus ancien est conservé et les copies vont en quarantaine avec restauration en 1 geste.",
        .reasonLargeFileBadge: "Volumineux >= 25 Mo",
        .reasonLargeFileSafety: "Vérification manuelle — déplacé dans la quarantaine locale pour restauration en 1 geste.",
        .reasonStaleDownloadBadge: "Ancien >= 60 jours",
        .reasonStaleDownloadSafety: "Vérification manuelle pour les téléchargements inactifs >= 60 jours ; quarantaine restaurable en 1 geste.",
        .reasonOversizedImageBadge: "Image lourde > 4 Mo",
        .reasonOversizedImageSafety: "Vérification manuelle — compression ImageIO en HEIC/JPEG avec mise en quarantaine de l’original pour restauration en 1 geste.",

        .shieldHeroEyebrow: "BOUCLIER DE CONFIDENTIALITÉ LOCAL",
        .shieldStatSpamAlerts: "Alertes spam",
        .shieldStatContactMerges: "Fusions contacts",
        .shieldStatExifTags: "Balises EXIF",
        .shieldHeroBody: "Détecte les invitations calendrier indésirables, sauvegarde un fichier .vcf avant toute fusion de contacts et supprime GPS/EXIF et traceurs d’URL.",
        .shieldPillAll: "Tout",
        .shieldPillCalendar: "Calendrier et Web",
        .shieldPillContacts: "Contacts + .vcf",
        .shieldPillPrivacy: "EXIF et liens",
        .calendarShieldHeader: "Bouclier anti-spam calendrier",
        .scanButton: "Analyser",
        .rescanButton: "Réanalyser",
        .purgeSpamEventsButton: "Purger les spams",
        .calendarAccountsGuideButton: "Guide des comptes",
        .safariHygieneHeader: "Hygiène notifications Web et données Safari",
        .safariHygieneBody: "Bloquez les notifications Web abusives et libérez des gigaoctets de cache Safari.",
        .contactsMergerHeader: "Fusion intelligente des contacts",
        .contactsSafetyPledge: "Sécurité obligatoire : sauvegarde .vcf horodatée avant toute fusion ou suppression.",
        .backupAndMergeButton: "Sauvegarder et fusionner",
        .cleanEmptyShellsButton: "Nettoyer les fiches vides",
        .latestVcfSnapshotLabel: "Dernière sauvegarde .vcf de secours",
        .exifScrubberHeader: "Nettoyeur EXIF / GPS et liens",
        .scrubPhotoExifButton: "Nettoyer EXIF photo",
        .scrubPdfButton: "Nettoyer PDF",
        .shareCleanButton: "Partager propre",
        .clipboardSanitizerHeader: "Nettoyeur de liens suivis (presse-papiers)",
        .cleanCopiedLinkButton: "Nettoyer le lien copié",
        .wipeClipboardButton: "Vider le presse-papiers",

        .languageCardHeader: "Langue de l’app",
        .languageCardSubtitle: "Actualisation instantanée · Détecte la langue de l’iPhone au premier lancement",
        .languageSystemDefault: "Langue du système",
        .storageBreakdownEyebrow: "RÉPARTITION DU STOCKAGE IPHONE",
        .availableLabel: "disponibles",
        .fullSuffix: "utilisé",
        .usedLabel: "Utilisé",
        .iosPurgeableLabel: "Purgeable iOS",
        .reclaimableLabel: "Libérable",
        .whatGrewHeader: "Ce qui a augmenté depuis la dernière analyse",
        .freeSpaceTrendLabel: "Évolution de l’espace libre",
        .unmaskingSystemDataHeader: "Comprendre les « Données système » iOS",
        .severityHealthyBadge: "Empreinte normale",
        .severityStagingBadge: "Cache temporaire élevé",
        .severityRunawayBadge: "Gonflement Données système détecté",
        .openIOSSettingsButton: "Ouvrir Réglages iOS",
        .scopeCleanableInApp: "Nettoyable dans l’app",
        .scopeRequiresIOSSettings: "Via Réglages iOS",
        .showAllSystemDataBuckets: "Afficher les 6 catégories Données système",
        .showFewerBuckets: "Afficher moins de catégories",
        .cleanupHistoryCardTitle: "Historique, récupération et journal (.txt)",
        .schedulesHeader: "Rappels d’analyse, alertes d’espace et Raccourcis",
        .scheduledReminderTitle: "Rappel d’analyse programmé (aucune suppression automatique)",
        .lowStorageAlertTitle: "Seuil d’alerte d’espace faible",
        .shortcutsReadyTitle: "Compatible Raccourcis Apple et Bouton Action",
        .thermalStateTitle: "État thermique",
        .powerBudgetTitle: "Gestion d’énergie",
        .lowPowerBadge: "Économie",
        .fullSpeedBadge: "Pleine vitesse",
        .cleanupHistorySheetTitle: "Historique et récupération",
        .exportTxtButton: "Exporter .txt",
        .restoreFilesButton: "Restaurer les fichiers",
        .protectedVaultSheetTitle: "Coffre protégé et mode",
        .syntheticDemoLibraryTitle: "Bibliothèque démo synthétique",
        .zeroNetworkTitle: "Zéro réseau · 100 % sur l’appareil",
        .protectedExclusionsHeader: "Exclusions protégées"
    ]

    private nonisolated static let japaneseTable: [L10nKey: String] = [
        .tabDeclutter: "整理",
        .tabSimilar: "類似",
        .tabFiles: "ファイル",
        .tabShield: "保護",
        .tabHealth: "状態",

        .headerSubtitleDeclutter: "100%デバイス完結の写真・メディア整理",
        .headerSubtitleSimilar: "64ビット知覚dHashと鮮明度ランキング",
        .headerSubtitleFiles: "このiPhone内 · ダウンロード & SHA-256重複検出",
        .headerSubtitleShield: "カレンダースパム保護・連絡先.vcf統合・EXIF削除",
        .headerSubtitleHealth: "システムデータ解説・容量推移・リマインダー",
        .vaultButton: "保護庫",
        .demoBadge: "デモ",
        .doneButton: "完了",
        .cancelButton: "キャンセル",
        .selectAllButton: "すべて選択",
        .undoButton: "元に戻す",
        .protectButton: "保護",
        .removeButton: "削除",
        .restoreButton: "復元",
        .exportButton: "書き出す",
        .whySafePrefix: "安全な理由:",
        .safeBadge: "安全",
        .reviewBadge: "確認",

        .welcomeTitle: "iPhoneをデバイス内で安全に整理",
        .welcomeBody: "類似連写、ピンぼけ写真、古いスクリーンショット、大容量4K動画をiPhone上だけで検出します。外部送信は一切ありません。",
        .scanPhotoLibraryButton: "写真ライブラリをスキャン",
        .tryDemoLibraryButton: "デモライブラリを試す",
        .smartDeclutterEyebrow: "スマート整理",
        .readyToReclaimSubtitle: "5つのカテゴリで空き容量を確保可能",
        .scanOrbLabel: "スキャン",
        .swipeDeclutterTitle: "スワイプ整理",
        .swipeDeclutterSubtitle: "左右スワイプと1タップ元に戻すで高速仕分け",
        .mediaOptimizerCardTitle: "動画・写真・Live圧縮",
        .mediaOptimizerCardSubtitle: "4K HEVC圧縮・4MB超の写真軽量化・静止画抽出",
        .mediaCategoriesHeader: "メディアカテゴリ",
        .mediaCategoriesHint: "タップで確認 · チェックで整理対象に追加",
        .recentlyDeletedPledgeTitle: "30日間のiOS「最近削除した項目」安全保証",
        .recentlyDeletedPledgeBody: "整理した写真や動画はApple標準の確認シート経由で「最近削除した項目」へ移動します。",
        .cleanSelectedButton: "選択項目を整理",
        .reclaimPrefix: "確保可能:",
        .selectedSuffix: "件を選択中",
        .itemsWord: "件",
        .cardsWord: "枚",

        .catSimilarTitle: "類似写真と連写",
        .catSimilarSubtitle: "最も鮮明なベストショットを残し重複候補を検出",
        .catSimilarSafety: "最も鮮明なベストショットは未選択のまま保持され、削除分も30日間「最近削除した項目」から復元できます。",
        .catScreenshotsTitle: "スクリーンショットと画面収録",
        .catScreenshotsSubtitle: "古い画面キャプチャと大容量の画面収録動画",
        .catScreenshotsSafety: "画面キャプチャと画面収録のみを対象とし、30日間「最近削除した項目」から復元可能です。",
        .catLargeVideosTitle: "大容量4K動画",
        .catLargeVideosSubtitle: "4K60・ProRes・スロー動画を大きい順に表示",
        .catLargeVideosSafety: "手動確認のみ（自動選択なし）— HEVC圧縮で残すか、30日間「最近削除した項目」から復元できます。",
        .catBlurryTitle: "ピンぼけ・誤撮影",
        .catBlurrySubtitle: "輪郭鮮明度の低い写真やポケット内の誤撮影",
        .catBlurrySafety: "手動確認のみ — 低鮮明度写真を検出しつつ、30日間「最近削除した項目」からいつでも復元可能です。",
        .catLivePhotosTitle: "大容量Live Photos",
        .catLivePhotosSubtitle: "追加容量を占めるモーション動画付き写真",
        .catLivePhotosSafety: "手動確認のみ — 高解像度の静止画を抽出して保存でき、元のLive Photoも30日間復元可能です。",

        .stagedSavingsEyebrow: "一時選択の削減容量",
        .stageTrashButton: "削除候補へ",
        .keepPhotoButton: "残す",
        .deckCompleteTitle: "仕分け完了！",
        .deckCompleteBody: "上のフィルタを切り替えるか「元に戻す」で直前の判定を見直せます。",
        .moveStagedToTrashButton: "候補を「最近削除した項目」へ移動",
        .recentlyDeletedRecoverySub: "iOS「最近削除した項目」で30日間復元可能",

        .mediaOptimizerTitle: "メディア最適化",
        .modeVideoCompressor: "HEVC動画",
        .modePhotoSqueezer: "写真軽量化",
        .modeLiveToStill: "Live → 静止画",
        .hevcEncoderEyebrow: "ハードウェアHEVCエンコーダ",
        .photoSqueezerEyebrow: "IMAGEIO 写真・画像ファイル軽量化",
        .stillExtractorEyebrow: "フル解像度静止画抽出",
        .preservesDateAndGPS: "撮影日時とGPSを保持",
        .hevcHeroBody: "大容量4K60/ProRes動画をApple Silicon上でローカル再エンコードします。外部送信はゼロです。",
        .photoSqueezerHeroBody: "4MBを超える非圧縮PNG・TIFF・BMP・HEIC・JPEG写真やスクリーンショット、「このiPhone内」の画像ファイルを解像度そのままImageIOで高効率圧縮します。",
        .liveStillHeroBody: "フル解像度の鮮明な静止画を抽出し、重いモーション動画分を削減します。",
        .hevcPresetHeader: "HEVC圧縮プリセット",
        .photoSqueezePresetHeader: "ImageIO写真軽量化プリセット",
        .moveOriginalsToggleTitle: "元の巨大ファイルを最近削除した項目 / 隔離庫へ移動",
        .moveOriginalsToggleBody: "写真は30日間「最近削除した項目」で復元可能、ファイルは隔離庫から1タップで復元可能です。",
        .oversizedVideosHeader: "大容量動画",
        .noOversizedVideos: "圧縮対象の大容量動画はありません。",
        .compressButton: "圧縮",
        .oversizedPhotosHeader: "大容量の写真・スクショ (> 4 MB)",
        .noOversizedPhotos: "4 MBを超える圧縮待ちの写真はありません。",
        .squeezeButton: "軽量化",
        .squeezeAllButton: "一括軽量化",
        .squeezeImageFileButton: "「このiPhone内」の画像を軽量化…",
        .oversizedImageFilesHeader: "このiPhone内の大容量画像",
        .heavyLivePhotosHeader: "大容量Live Photos",
        .noHeavyLivePhotos: "対象のLive Photosはありません。",
        .convertAllButton: "一括変換",
        .extractButton: "抽出",
        .completedOptimizationsHeader: "完了した最適化",
        .presetHevc1080Title: "1080p HEVC バランス",
        .presetHevc1080Subtitle: "ハードウェアH.265 1080p · 最大削減 (60〜78%軽量化)",
        .presetHevc4KTitle: "4K HEVC 高効率",
        .presetHevc4KSubtitle: "ハードウェアH.265 4K · UHD高精細を維持 (48〜62%軽量化)",
        .presetPhotoLosslessHEICTitle: "視覚的ロスレス HEIC",
        .presetPhotoLosslessHEICSubtitle: "ImageIO HEIC q0.86 · 解像度維持でPNG/TIFF比55〜85%削減",
        .presetPhotoCompactHEICTitle: "高圧縮コンパクト HEIC",
        .presetPhotoCompactHEICSubtitle: "ImageIO HEIC q0.74 · 空き容量を最大化 (65〜90%削減)",
        .presetPhotoUniversalJPEGTitle: "高互換ユニバーサル JPEG",
        .presetPhotoUniversalJPEGSubtitle: "ImageIO JPEG q0.82 · フル解像度のまま高い互換性",

        .perceptualClustersEyebrow: "知覚類似グループ",
        .bestKeptBadge: "ベスト保持",
        .bestShotKeptBadge: "ベストショット · 保持",
        .burstGroupsSummary: "件の連写グループ · ベストショットは常に保護",
        .noRedundantBurstsTitle: "重複する連写は見つかりませんでした",
        .noRedundantBurstsScannedBody: "ライブラリ内のすべての写真は固有の特徴を持っています。",
        .noRedundantBurstsInitialBody: "スキャンを実行するかデモライブラリを読み込んでベストショット比較を確認できます。",
        .cleanCopiesButton: "重複分を整理",
        .keepLabel: "残す",

        .downloadsArchivesEyebrow: "ダウンロードとアーカイブ",
        .pickDownloadsHint: "「ダウンロード」または「このiPhone内」のフォルダを選択",
        .pickFolderButton: "フォルダを選択",
        .filterAllClutter: "すべて",
        .filterDuplicates: "SHA-256重複",
        .filterLargeFiles: "大容量 >= 25 MB",
        .filterStaleFiles: "長期未更新 >= 60日",
        .filterOversizedImages: "画像 > 4 MB",
        .noMatchingFilesTitle: "該当する不要ファイルはありません",
        .noMatchingFilesBody: "「フォルダを選択」から「このiPhone内 → ダウンロード」を選ぶか、デモライブラリをお試しください。",
        .removeFilesButton: "ファイルを整理",
        .removeSelectedFilesAlertTitle: "選択したファイルを整理しますか？",
        .reasonExactDuplicateBadge: "完全一致 SHA-256重複",
        .reasonExactDuplicateSafety: "SHA-256ハッシュでバイト単位の完全一致を確認済み。最古の元ファイルを残し、整理分は隔離庫から1タップ復元可能です。",
        .reasonLargeFileBadge: "大容量 >= 25 MB",
        .reasonLargeFileSafety: "手動確認のみ — アプリ内の復元隔離庫へ移動するため1タップで元の場所へ復元できます。",
        .reasonStaleDownloadBadge: "60日以上未更新",
        .reasonStaleDownloadSafety: "60日以上変更のないダウンロードを手動確認 — 隔離庫で1タップ復元に対応します。",
        .reasonOversizedImageBadge: "大容量画像 > 4 MB",
        .reasonOversizedImageSafety: "手動確認のみ — ImageIOでHEIC/JPEGへ軽量化し、元画像は隔離庫から1タップで復元可能です。",

        .shieldHeroEyebrow: "オンデバイス・プライバシー＆衛生保護",
        .shieldStatSpamAlerts: "スパム警告",
        .shieldStatContactMerges: "連絡先統合",
        .shieldStatExifTags: "EXIF項目",
        .shieldHeroBody: "不審なカレンダー招待の検出、統合前の必須.vcfバックアップ、写真GPS/EXIF削除と追跡URL除去を端末内で実行します。",
        .shieldPillAll: "すべて",
        .shieldPillCalendar: "カレンダー・Web",
        .shieldPillContacts: "連絡先 + .vcf",
        .shieldPillPrivacy: "EXIF・リンク",
        .calendarShieldHeader: "カレンダースパム＆フィッシング保護",
        .scanButton: "スキャン",
        .rescanButton: "再スキャン",
        .purgeSpamEventsButton: "スパム予定を削除",
        .calendarAccountsGuideButton: "アカウント削除手順",
        .safariHygieneHeader: "Safari Webプッシュ通知とサイトデータ整理",
        .safariHygieneBody: "不審なWebプッシュ通知を止め、数GBのSafariキャッシュを解放します。",
        .contactsMergerHeader: "スマート連絡先統合",
        .contactsSafetyPledge: "必須安全保護: 統合・削除の前に日時付き.vcfバックアップを自動保存します。",
        .backupAndMergeButton: "バックアップして統合",
        .cleanEmptyShellsButton: "空の連絡先を整理",
        .latestVcfSnapshotLabel: "最新の.vcf復元スナップショット",
        .exifScrubberHeader: "EXIF / GPS削除 ＆ 追跡リンク浄化",
        .scrubPhotoExifButton: "写真のEXIF削除",
        .scrubPdfButton: "PDF情報削除",
        .shareCleanButton: "クリーン共有",
        .clipboardSanitizerHeader: "クリップボード追跡URLクリーナー",
        .cleanCopiedLinkButton: "コピーしたURLを浄化",
        .wipeClipboardButton: "クリップボード消去",

        .languageCardHeader: "アプリの言語",
        .languageCardSubtitle: "タップで即時切り替え · 初回起動時にiPhoneの言語を自動検出",
        .languageSystemDefault: "システムのデフォルト",
        .storageBreakdownEyebrow: "IPHONEストレージ内訳",
        .availableLabel: "空き",
        .fullSuffix: "使用中",
        .usedLabel: "使用済み",
        .iosPurgeableLabel: "iOSパージ可能",
        .reclaimableLabel: "確保可能",
        .whatGrewHeader: "前回スキャンからの増減",
        .freeSpaceTrendLabel: "空き容量の推移",
        .unmaskingSystemDataHeader: "iOS「システムデータ」の正体を解説",
        .severityHealthyBadge: "正常範囲",
        .severityStagingBadge: "一時キャッシュ多め",
        .severityRunawayBadge: "システムデータ肥大化を検出",
        .openIOSSettingsButton: "iOSの「設定」を開く",
        .scopeCleanableInApp: "アプリ内で整理可能",
        .scopeRequiresIOSSettings: "iOS設定が必要",
        .showAllSystemDataBuckets: "システムデータの全6項目を表示",
        .showFewerBuckets: "表示を折りたたむ",
        .cleanupHistoryCardTitle: "整理履歴・1タップ復元・ログ書き出し (.txt)",
        .schedulesHeader: "スキャン通知・容量不足アラート・ショートカット",
        .scheduledReminderTitle: "定期スキャン通知（自動削除は一切しません）",
        .lowStorageAlertTitle: "空き容量低下アラートのしきい値",
        .shortcutsReadyTitle: "Appleショートカット・アクションボタン対応",
        .thermalStateTitle: "サーマル状態",
        .powerBudgetTitle: "電力モード",
        .lowPowerBadge: "低電力",
        .fullSpeedBadge: "フル速度",
        .cleanupHistorySheetTitle: "整理履歴と復元",
        .exportTxtButton: ".txt書き出し",
        .restoreFilesButton: "ファイルを復元",
        .protectedVaultSheetTitle: "保護庫とデモモード",
        .syntheticDemoLibraryTitle: "合成デモライブラリ",
        .zeroNetworkTitle: "通信ゼロ · 100%デバイス内処理",
        .protectedExclusionsHeader: "保護された除外項目"
    ]

    private nonisolated static let simplifiedChineseTable: [L10nKey: String] = [
        .tabDeclutter: "清理",
        .tabSimilar: "相似",
        .tabFiles: "文件",
        .tabShield: "防护",
        .tabHealth: "健康",

        .headerSubtitleDeclutter: "100% 本地设备端照片与媒体清理",
        .headerSubtitleSimilar: "64 位感知 dHash 与清晰度优选",
        .headerSubtitleFiles: "我的 iPhone · 下载项与 SHA-256 去重",
        .headerSubtitleShield: "日历防垃圾、通讯录 .vcf 合并与 EXIF 清理",
        .headerSubtitleHealth: "系统数据解析、空间趋势与智能提醒",
        .vaultButton: "保护库",
        .demoBadge: "演示",
        .doneButton: "完成",
        .cancelButton: "取消",
        .selectAllButton: "全选",
        .undoButton: "撤销",
        .protectButton: "保护",
        .removeButton: "移除",
        .restoreButton: "恢复",
        .exportButton: "导出",
        .whySafePrefix: "安全保障：",
        .safeBadge: "安全",
        .reviewBadge: "审阅",

        .welcomeTitle: "在本地安全清理你的 iPhone",
        .welcomeBody: "直接在本机识别相似连拍、模糊废片、旧截图与超大 4K 视频，全程零云端上传。",
        .scanPhotoLibraryButton: "扫描我的照片图库",
        .tryDemoLibraryButton: "体验演示图库",
        .smartDeclutterEyebrow: "智能清理",
        .readyToReclaimSubtitle: "可在 5 个类别中释放空间",
        .scanOrbLabel: "扫描",
        .swipeDeclutterTitle: "滑动快筛",
        .swipeDeclutterSubtitle: "流畅左右滑卡整理，支持一键撤销",
        .mediaOptimizerCardTitle: "视频、照片与实况压缩",
        .mediaOptimizerCardSubtitle: "4K HEVC 压缩、>4 MB 大图瘦身与实况转静态",
        .mediaCategoriesHeader: "媒体类别",
        .mediaCategoriesHint: "点按卡片查看 · 勾选加入清理队列",
        .recentlyDeletedPledgeTitle: "iOS“最近删除”30 天安全兜底",
        .recentlyDeletedPledgeBody: "每张照片或视频均通过 Apple 原生确认弹窗移入“最近删除”，30 天内可随时找回。",
        .cleanSelectedButton: "清理已选",
        .reclaimPrefix: "释放",
        .selectedSuffix: "项已选",
        .itemsWord: "项",
        .cardsWord: "张",

        .catSimilarTitle: "相似与连拍照片",
        .catSimilarSubtitle: "自动保留最清晰最佳照片，标记冗余连拍",
        .catSimilarSafety: "清晰度最高的最佳照片保持未选中；移除副本在 iOS“照片 → 最近删除”中保留 30 天可恢复。",
        .catScreenshotsTitle: "截屏与录屏",
        .catScreenshotsSubtitle: "旧屏幕截图与高码率屏幕录制",
        .catScreenshotsSafety: "仅标记截屏与屏幕录制；所有移除项目均可在“最近删除”中 30 天内恢复。",
        .catLargeVideosTitle: "超大 4K 视频",
        .catLargeVideosSubtitle: "按体积排序的 4K60、ProRes 与慢动作视频",
        .catLargeVideosSafety: "仅限手动审阅，绝不自动勾选；可通过 HEVC 无损观感压缩或在 30 天内从“最近删除”恢复。",
        .catBlurryTitle: "模糊与误拍照片",
        .catBlurrySubtitle: "边缘清晰度低与口袋误触抓拍",
        .catBlurrySafety: "仅限手动审阅 — 识别低锐度废片，同时保留 30 天“最近删除”恢复保障。",
        .catLivePhotosTitle: "大体积实况照片",
        .catLivePhotosSubtitle: "占用额外空间的配对动态视频帧",
        .catLivePhotosSafety: "仅限手动审阅 — 可先提取全分辨率高清静态照片，原实况照片同样可在 30 天内恢复。",

        .stagedSavingsEyebrow: "待清理空间",
        .stageTrashButton: "加入待删",
        .keepPhotoButton: "保留照片",
        .deckCompleteTitle: "本组已审阅完毕！",
        .deckCompleteBody: "可在上方切换筛选条件，或点按“撤销”修改上一步操作。",
        .moveStagedToTrashButton: "将待删项移入最近删除",
        .recentlyDeletedRecoverySub: "iOS“最近删除”支持 30 天内恢复",

        .mediaOptimizerTitle: "媒体压缩优化器",
        .modeVideoCompressor: "HEVC 视频",
        .modePhotoSqueezer: "大图瘦身",
        .modeLiveToStill: "实况 → 静态",
        .hevcEncoderEyebrow: "硬件级 HEVC 编码器",
        .photoSqueezerEyebrow: "IMAGEIO 照片与图像文件瘦身",
        .stillExtractorEyebrow: "全分辨率静态照片提取",
        .preservesDateAndGPS: "保留拍摄时间与定位",
        .hevcHeroBody: "利用 Apple 芯片在本地重编码 4K60/ProRes 大视频，零帧上传云端。",
        .photoSqueezerHeroBody: "通过 ImageIO 将超过 4 MB 的未压缩 PNG、TIFF、BMP、HEIC 与 JPEG 照片、截图及“我的 iPhone”图像文件瘦身为高效 HEIC/JPEG，完整保留原始像素尺寸。",
        .liveStillHeroBody: "提取全分辨率清晰静态照片，并将占空间的动态视频移入“最近删除”。",
        .hevcPresetHeader: "HEVC 视频压缩预设",
        .photoSqueezePresetHeader: "ImageIO 照片瘦身预设",
        .moveOriginalsToggleTitle: "优化后将超大原件移入最近删除 / 隔离区",
        .moveOriginalsToggleBody: "原照片在 iOS“最近删除”保留 30 天；原文件在本地隔离区支持一键恢复。",
        .oversizedVideosHeader: "超大视频",
        .noOversizedVideos: "暂无待压缩的超大视频。",
        .compressButton: "压缩",
        .oversizedPhotosHeader: "超大照片与截图 (> 4 MB)",
        .noOversizedPhotos: "暂无超过 4 MB 的待瘦身照片。",
        .squeezeButton: "瘦身",
        .squeezeAllButton: "全部瘦身",
        .squeezeImageFileButton: "压缩“我的 iPhone”中的图片…",
        .oversizedImageFilesHeader: "“我的 iPhone”超大图片",
        .heavyLivePhotosHeader: "大体积实况照片",
        .noHeavyLivePhotos: "暂无剩余的大体积实况照片。",
        .convertAllButton: "全部转换",
        .extractButton: "提取",
        .completedOptimizationsHeader: "已完成的优化",
        .presetHevc1080Title: "1080p HEVC 均衡",
        .presetHevc1080Subtitle: "硬件 H.265 1080p · 最佳体积节省（缩小 60–78%）",
        .presetHevc4KTitle: "4K HEVC 高效保真",
        .presetHevc4KSubtitle: "硬件 H.265 4K · 保留完整超清细节（缩小 48–62%）",
        .presetPhotoLosslessHEICTitle: "视觉无损 HEIC",
        .presetPhotoLosslessHEICSubtitle: "ImageIO HEIC q0.86 · 原始像素尺寸，比 PNG/TIFF 小 55–85%",
        .presetPhotoCompactHEICTitle: "高效紧凑 HEIC",
        .presetPhotoCompactHEICSubtitle: "ImageIO HEIC q0.74 · 最大化节省存储空间（缩小 65–90%）",
        .presetPhotoUniversalJPEGTitle: "通用兼容 JPEG",
        .presetPhotoUniversalJPEGSubtitle: "ImageIO JPEG q0.82 · 保留完整分辨率且跨平台兼容",

        .perceptualClustersEyebrow: "感知相似分组",
        .bestKeptBadge: "最佳保留",
        .bestShotKeptBadge: "最佳照片 · 已保留",
        .burstGroupsSummary: "组连拍 · 最佳照片始终安全保留",
        .noRedundantBurstsTitle: "未发现冗余连拍",
        .noRedundantBurstsScannedBody: "图库中的每张照片均具有独特的感知特征。",
        .noRedundantBurstsInitialBody: "运行智能扫描或加载演示图库即可并排对比最佳照片。",
        .cleanCopiesButton: "清理副本",
        .keepLabel: "保留",

        .downloadsArchivesEyebrow: "下载项与归档文件",
        .pickDownloadsHint: "选择“下载项”或“我的 iPhone”中的任意文件夹",
        .pickFolderButton: "选择文件夹",
        .filterAllClutter: "全部冗余",
        .filterDuplicates: "SHA-256 重复项",
        .filterLargeFiles: "大文件 >= 25 MB",
        .filterStaleFiles: "陈旧 >= 60天",
        .filterOversizedImages: "大图 > 4 MB",
        .noMatchingFilesTitle: "未发现匹配的文件冗余",
        .noMatchingFilesBody: "点按“选择文件夹”授权扫描“我的 iPhone → 下载项”，或体验演示图库。",
        .removeFilesButton: "清理文件",
        .removeSelectedFilesAlertTitle: "移入隔离区清理所选文件？",
        .reasonExactDuplicateBadge: "SHA-256 完全重复",
        .reasonExactDuplicateSafety: "通过流式 SHA-256 校验字节完全一致；最早的原始文件保持不动，清理项移入隔离区支持一键恢复。",
        .reasonLargeFileBadge: "大文件 >= 25 MB",
        .reasonLargeFileSafety: "仅限手动审阅 — 先移入本地恢复隔离区，支持随时一键恢复。",
        .reasonStaleDownloadBadge: "陈旧文件 >= 60 天",
        .reasonStaleDownloadSafety: "仅限手动审阅超过 60 天未修改的下载项；本地隔离保存，支持一键恢复。",
        .reasonOversizedImageBadge: "超大图片 > 4 MB",
        .reasonOversizedImageSafety: "仅限手动审阅 — 通过 ImageIO 瘦身为 HEIC/JPEG，原图移入本地隔离区支持一键恢复。",

        .shieldHeroEyebrow: "设备端隐私与安全卫生防护",
        .shieldStatSpamAlerts: "垃圾日历警告",
        .shieldStatContactMerges: "联系人合并",
        .shieldStatExifTags: "EXIF 标签",
        .shieldHeroBody: "本地排查恶意日历订阅、合并重复联系人前强制备份 .vcf 快照，并清除照片 GPS/EXIF 与链接追踪参数。",
        .shieldPillAll: "全部防护",
        .shieldPillCalendar: "日历与网页",
        .shieldPillContacts: "通讯录 + .vcf",
        .shieldPillPrivacy: "EXIF 与链接",
        .calendarShieldHeader: "日历垃圾广告与钓鱼防护",
        .scanButton: "扫描",
        .rescanButton: "重新扫描",
        .purgeSpamEventsButton: "清除垃圾日程",
        .calendarAccountsGuideButton: "日历账户指南",
        .safariHygieneHeader: "Safari 网页推送与网站数据清理",
        .safariHygieneBody: "拦截恶意主屏幕网页通知，并释放数 GB 的 Safari 网站缓存数据。",
        .contactsMergerHeader: "智能通讯录去重合并",
        .contactsSafetyPledge: "强制安全机制：任何合并或清理前自动保存带时间戳的 .vcf 备份。",
        .backupAndMergeButton: "备份并合并",
        .cleanEmptyShellsButton: "清理空白名片",
        .latestVcfSnapshotLabel: "最新 .vcf 恢复快照",
        .exifScrubberHeader: "EXIF / GPS 抹除与链接净化",
        .scrubPhotoExifButton: "抹除照片 EXIF",
        .scrubPdfButton: "抹除 PDF 元数据",
        .shareCleanButton: "分享纯净文件",
        .clipboardSanitizerHeader: "剪贴板追踪链接净化器",
        .cleanCopiedLinkButton: "净化已复制链接",
        .wipeClipboardButton: "清空剪贴板",

        .languageCardHeader: "应用语言",
        .languageCardSubtitle: "点按即时切换界面语言 · 首次启动自动识别 iPhone 语言",
        .languageSystemDefault: "跟随系统默认",
        .storageBreakdownEyebrow: "IPHONE 存储空间分布",
        .availableLabel: "可用",
        .fullSuffix: "已用",
        .usedLabel: "已使用",
        .iosPurgeableLabel: "iOS 可清除缓存",
        .reclaimableLabel: "可释放",
        .whatGrewHeader: "距上次扫描的空间增长",
        .freeSpaceTrendLabel: "可用空间趋势",
        .unmaskingSystemDataHeader: "揭秘 iOS“系统数据”",
        .severityHealthyBadge: "占用正常",
        .severityStagingBadge: "暂存缓存偏高",
        .severityRunawayBadge: "检测到系统数据异常膨胀",
        .openIOSSettingsButton: "打开 iOS 设置",
        .scopeCleanableInApp: "可在应用内清理",
        .scopeRequiresIOSSettings: "需在 iOS 设置中操作",
        .showAllSystemDataBuckets: "查看全部 6 项系统数据组成",
        .showFewerBuckets: "收起列表",
        .cleanupHistoryCardTitle: "清理历史、一键恢复与日志导出 (.txt)",
        .schedulesHeader: "定时扫描提醒、低空间预警与快捷指令",
        .scheduledReminderTitle: "定时扫描提醒（绝不在后台自动删除）",
        .lowStorageAlertTitle: "低存储空间预警阈值",
        .shortcutsReadyTitle: "支持 Apple 快捷指令、操作按钮与轻点背面",
        .thermalStateTitle: "机身温控状态",
        .powerBudgetTitle: "电源性能模式",
        .lowPowerBadge: "低电量模式",
        .fullSpeedBadge: "全速运行",
        .cleanupHistorySheetTitle: "清理历史与恢复",
        .exportTxtButton: "导出 .txt",
        .restoreFilesButton: "恢复文件",
        .protectedVaultSheetTitle: "受保护排除库与模式",
        .syntheticDemoLibraryTitle: "合成演示图库",
        .zeroNetworkTitle: "零网络请求 · 100% 本地运行",
        .protectedExclusionsHeader: "受保护的排除项"
    ]
}
