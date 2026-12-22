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
    // Brand & Badges
    case appBrandName
    case recBadge
    case uhd4KBadge
    case liveBadge
    case webCalBadge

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

    // Common Formatted Patterns
    case percentValue
    case approxValue
    case positiveValue
    case negativeValue
    case negativePercentParen
    case buttonWithCount
    case countWithLabel
    case pairSeparatedByDot
    case bulletItemLine
    case beforeToAfterLine
    case beforeToApproxAfterPercentLine
    case resolutionBeforeToApproxAfterPercentLine
    case whySafeLine
    case reclaimAmountLine
    case selectedCountSummary
    case cardsCountBadge
    case categoryItemsSelectedSummary
    case systemDefaultWithLanguage
    case usedPercentFullBadge

    // Declutter Tab & Scan Stages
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
    case scanStageIdleComplete
    case scanStageDemoSummary
    case scanStageComputingDHash
    case scanStageEvaluatingSharpness
    case scanStageRankingBestShots
    case scanStageNeedPermission
    case scanStagePreparingPhotoKit
    case scanStageAnalyzingProgress
    case scanStageAnalyzedTotal

    // PhotoKit Fallback Titles & Subtitles
    case fallbackPhotoTitle
    case fallbackScreenshotTitle
    case fallbackVideoTitle
    case fallbackLivePhotoTitle
    case subtitleScreenRecording
    case subtitlePNGScreenshot
    case subtitleVideoResolution
    case subtitleSoftFocus
    case subtitleLivePhotoResolution
    case subtitlePhotoResolutionSharpness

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

    // Swipe Declutter Sheet & Filters
    case stagedSavingsEyebrow
    case stageTrashButton
    case keepPhotoButton
    case deckCompleteTitle
    case deckCompleteBody
    case moveStagedToTrashButton
    case recentlyDeletedRecoverySub
    case swipeFilterRecent
    case swipeFilterScreenshots
    case swipeStagedAndKeptSummary
    case swipeRemainingInDeckSummary
    case swipeStampKeep
    case swipeStampStageTrash
    case keepProtectedInVaultAccessibility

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

    // Similar Tab & Cluster Windows
    case perceptualClustersEyebrow
    case bestKeptBadge
    case bestShotKeptBadge
    case burstGroupsSummary
    case burstGroupsCountSummary
    case dHashThresholdBadge
    case sharpnessScoreBadge
    case clusterWindowSeconds
    case clusterWindowMinutes
    case clusterWindowDuplicates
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
    case removeSelectedFilesDemoMessage
    case removeSelectedFilesLiveMessage
    case sha256DuplicateOfLine
    case demoFolderDownloadsLabel
    case demoFolderDocumentsLabel
    case reasonExactDuplicateBadge
    case reasonExactDuplicateSafety
    case reasonLargeFileBadge
    case reasonLargeFileSafety
    case reasonStaleDownloadBadge
    case reasonStaleDownloadSafety
    case reasonOversizedImageBadge
    case reasonOversizedImageSafety

    // Shield Tab, Calendar, Contacts & EXIF Hygiene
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
    case calendarScanPromptBody
    case calendarZeroThreatsBody
    case subscribedCalendarDeleteGuide
    case calendarReasonScarewareBadge
    case calendarReasonSuspiciousDomainBadge
    case calendarReasonRogueSubscribedBadge
    case calendarReasonDailySpamBadge
    case calendarMatchedKeywordIndicator
    case calendarPhishingTLDIndicator
    case calendarSubscribedIndicator
    case calendarDailyAlertIndicator
    case safariHygieneHeader
    case safariHygieneBody
    case safariGuideStep1
    case safariGuideStep2
    case safariGuideStep3
    case contactsMergerHeader
    case contactsSafetyPledge
    case backupAndMergeButton
    case cleanEmptyShellsButton
    case latestVcfSnapshotLabel
    case contactUnnamedPlaceholder
    case contactMergedPlaceholder
    case contactMatchSharedPhone
    case contactMatchSharedEmail
    case contactMatchIdenticalName
    case contactMatchDuplicateFields
    case contactIncompleteMissingName
    case contactIncompleteMissingReachability
    case contactClusterHeaderLine
    case contactClusterDetailLine
    case vcfBackupSummaryLine
    case exifScrubberHeader
    case scrubPhotoExifButton
    case scrubPdfButton
    case shareCleanButton
    case privacyTagExactGPS
    case privacyTagExactGPSWithSample
    case privacyTagExifSummary
    case privacyTagDeviceSummary
    case clipboardSanitizerHeader
    case cleanCopiedLinkButton
    case wipeClipboardButton
    case removedTrackingParamsLine

    // Health Tab, Language Switcher, Trends, System Data, Schedules & Sheets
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
    case trendCat4KVideos
    case trendCatScreenshots
    case trendCatSimilarBursts
    case trendCatLivePhotos
    case trendCatBlurryShots
    case trendCatDownloadsFiles
    case trendNoChange
    case unmaskingSystemDataHeader
    case severityHealthyBadge
    case severityStagingBadge
    case severityRunawayBadge
    case openIOSSettingsButton
    case scopeCleanableInApp
    case scopeRequiresIOSSettings
    case showAllSystemDataBuckets
    case showFewerBuckets
    case sysFootprintRangeGB
    case sysCompSafariTitle
    case sysCompSafariExplanation
    case sysCompSafariAction
    case sysCompMessagesTitle
    case sysCompMessagesExplanation
    case sysCompMessagesAction
    case sysCompOtaTitle
    case sysCompOtaExplanation
    case sysCompOtaAction
    case sysCompFilesTitle
    case sysCompFilesExplanation
    case sysCompFilesAction
    case sysCompVoicesTitle
    case sysCompVoicesExplanation
    case sysCompVoicesAction
    case sysCompApfsTitle
    case sysCompApfsExplanation
    case sysCompApfsAction
    case sysStep1RemoveOtaAndTrash
    case sysStep2PurgeSafariCaches
    case sysStep3RestartForCacheDelete
    case sysDiagRunawayHeadline
    case sysDiagRunawaySummary
    case sysDiagStagingHeadline
    case sysDiagStagingSummary
    case sysDiagHealthyHeadline
    case sysDiagHealthySummary
    case cleanupHistoryCardTitle
    case cleanupHistorySummaryLine
    case schedulesHeader
    case scheduledReminderTitle
    case cadenceOffTitle
    case cadenceWeeklyTitle
    case cadenceMonthlyTitle
    case cadenceOffDesc
    case cadenceWeeklyDesc
    case cadenceMonthlyDesc
    case lowStorageAlertTitle
    case thresholdGBLabel
    case lowStorageAlertNotificationTitle
    case lowStorageAlertBodyWithReclaim
    case lowStorageAlertBodyScanPrompt
    case scheduledNotificationTitle
    case scheduledNotificationBody
    case shortcutsReadyTitle
    case shortcutsReadyBody
    case thermalStateTitle
    case thermalNominalTitle
    case thermalFairTitle
    case thermalSeriousTitle
    case thermalCriticalTitle
    case thermalNominalDesc
    case thermalFairDesc
    case thermalSeriousDesc
    case thermalCriticalDesc
    case powerBudgetTitle
    case lowPowerBadge
    case fullSpeedBadge
    case lowPowerStatusBody
    case fullSpeedStatusBody
    case cleanupHistorySheetTitle
    case cleanupLedgerEyebrow
    case cleanupBatchesBadge
    case cleanupLedgerHeroBody
    case exportPlainTextLogButton
    case noCleanupsRecordedTitle
    case noCleanupsRecordedBody
    case exportTxtButton
    case restoreFilesButton
    case cleanupKindPhotoDeclutter
    case cleanupKindSwipeDeclutter
    case cleanupKindVideoCompression
    case cleanupKindPhotoSqueeze
    case cleanupKindLiveToStill
    case cleanupKindFilesCleanup
    case recoveryBadgeRecentlyDeletedDaysLeft
    case recoveryBadgeRecentlyDeletedExpired
    case recoveryBadgeQuarantinedCount
    case recoveryBadgeRestored
    case recoveryBadgeOptimizedCopySaved
    case recoveryBadgeDemoSimulated
    case recoveryBadgePermanentlyRemoved
    case errorMediaNoSavings
    case scanStageAnalyzedNewest
    case toastFilesQuarantineFailed
    case toastRestoreFailed
    case toastOriginalsKept
    case confirmPurgeSpamTitle
    case confirmPurgeSpamBody
    case confirmMergeContactsTitle
    case confirmMergeContactsBody
    case confirmRemoveShellsTitle
    case confirmRemoveShellsBody
    case confirmRestoreContactsTitle
    case confirmRestoreContactsBody
    case emptyQuarantineButton
    case confirmEmptyQuarantineTitle
    case confirmEmptyQuarantineBody
    case toastQuarantineEmptied
    case logAuditHeaderTitle
    case logAuditGeneratedLine
    case logAuditLifetimeReclaimedLine
    case logAuditTotalBatchesLine
    case logAuditNoEntriesLine
    case logAuditItemsAndReclaimedLine
    case logAuditRecoveryLine
    case protectedVaultSheetTitle
    case syntheticDemoLibraryTitle
    case syntheticDemoLibraryBody
    case zeroNetworkTitle
    case zeroNetworkBody
    case protectedExclusionsHeader
    case protectedExclusionsEmptyBody

    // AppIntents & Apple Shortcuts
    case shortcutCheckStorageTitle
    case shortcutCheckStorageDesc
    case shortcutCheckStorageShortTitle
    case shortcutOpenSwipeTitle
    case shortcutOpenSwipeDesc
    case shortcutOpenSwipeShortTitle
    case shortcutFindVideosTitle
    case shortcutFindVideosDesc
    case shortcutFindVideosShortTitle
    case shortcutStorageHealthSummary

    // Live Toasts, Progress Banners & Error Messages
    case toastDemoLoaded
    case toastEnableNotificationsInSettings
    case toastReminderScheduled
    case toastReminderOff
    case toastLowStorageAlertSet
    case toastLowStorageAlertOff
    case toastSimulatedRestoreQuarantined
    case toastRestoredQuarantined
    case toastSimulatedSwipeTrash
    case toastMovedSwipeTrash
    case toastTrashCancelled
    case progressHevcEncoding
    case toastSimulatedHevcSaved
    case toastHevcSaved
    case progressExtractingStills
    case toastSimulatedLiveToStill
    case toastExtractedStills
    case progressSqueezingPhotos
    case toastSimulatedPhotoSqueeze
    case toastPhotoSqueezed
    case toastPhotosAlreadyCompact
    case toastSimulatedFileSqueeze
    case toastFileSqueezed
    case toastDemoCalendarScanned
    case toastGrantCalendarAccess
    case toastCalendarScanComplete
    case toastSimulatedPurgeSpam
    case toastPurgedSpamEvents
    case toastPurgeSpamFailed
    case toastContactsScanDemo
    case toastGrantContactsAccess
    case toastDemoMergedContacts
    case toastMergedContacts
    case toastDemoRemovedIncompleteContacts
    case toastRemovedIncompleteContacts
    case toastDemoRestoredContacts
    case toastRestoredContacts
    case toastRestoreContactsFailed
    case toastStrippedPhotoMetadata
    case toastCouldNotScrubPDF
    case toastStrippedPDFMetadata
    case toastClipboardEmpty
    case toastStrippedTrackingTags
    case toastLinkAlreadyClean
    case toastClipboardWiped
    case toastProtectedInVault
    case toastSimulatedMediaDeleted
    case toastMovedMediaToRecentlyDeleted
    case toastCleanupCancelled
    case toastSimulatedFilesQuarantined
    case toastFilesQuarantined
    case errorImageUnreadable
    case errorImageDestinationFailed
    case errorImageEncodeFailed
    case errorImageAlreadyOptimal
    case errorContactsEmptyVCard
    case errorContactsInvalidVCard
    case errorScrubImageUnreadable
    case errorScrubDestinationFailed
    case errorScrubFinalizeFailed
    case errorScrubPDFUnreadable
    case errorMediaAssetNotFound
    case errorMediaAVAssetUnavailable
    case errorMediaExportSessionUnavailable
    case errorMediaExportFailed
    case errorMediaStillResourceMissing
}

/// Live observable localizer supporting automatic first-launch system detection and instant in-app switching.
@MainActor
public final class AppLocalizer: ObservableObject {
    public nonisolated static let overrideDefaultsKey = "clearmyiphone.locale_override"

    public static let shared = AppLocalizer()

    @Published public private(set) var locale: AppLocale
    @Published public private(set) var overrideLocale: AppLocale?

    /// Alias for the active resolved `AppLocale` (`overrideLocale ?? detectedSystemLocale`).
    public var resolvedLocale: AppLocale {
        locale
    }

    /// Alias for reading or updating the explicit user language override (`nil` = System Default).
    public var selectedOverride: AppLocale? {
        get { overrideLocale }
        set { setOverride(newValue) }
    }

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

    public func f(_ key: L10nKey, _ args: CustomStringConvertible...) -> String {
        Self.formatArray(key, locale: locale, args: args)
    }

    public nonisolated static func currentSavedOrSystemLocale(
        userDefaults: UserDefaults = .standard
    ) -> AppLocale {
        if let raw = userDefaults.string(forKey: overrideDefaultsKey),
           let saved = AppLocale(rawValue: raw) {
            return saved
        }
        return AppLocale.resolve(preferredLanguages: Locale.preferredLanguages)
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

    public nonisolated static func format(
        _ key: L10nKey,
        locale: AppLocale,
        _ args: CustomStringConvertible...
    ) -> String {
        formatArray(key, locale: locale, args: args)
    }

    public nonisolated static func formatArray(
        _ key: L10nKey,
        locale: AppLocale,
        args: [CustomStringConvertible]
    ) -> String {
        var result = string(key, locale: locale)
        for (idx, value) in args.enumerated() {
            result = result.replacingOccurrences(of: "{\(idx)}", with: value.description)
        }
        return result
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

    // MARK: - 1. English (en)

    private nonisolated static let englishTable: [L10nKey: String] = [
        .appBrandName: "ClearMyiPhone",
        .recBadge: "REC",
        .uhd4KBadge: "4K",
        .liveBadge: "Live",
        .webCalBadge: "WebCal",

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

        .percentValue: "{0}%",
        .approxValue: "~{0}",
        .positiveValue: "+{0}",
        .negativeValue: "-{0}",
        .negativePercentParen: "(-{0}%)",
        .buttonWithCount: "{0} ({1})",
        .countWithLabel: "{0} {1}",
        .pairSeparatedByDot: "{0} · {1}",
        .bulletItemLine: "• {0}",
        .beforeToAfterLine: "{0} → {1}",
        .beforeToApproxAfterPercentLine: "{0} → ~{1} (-{2}%)",
        .resolutionBeforeToApproxAfterPercentLine: "{0} · {1} → ~{2} (-{3}%)",
        .whySafeLine: "Why safe: {0}",
        .reclaimAmountLine: "Reclaim {0}",
        .selectedCountSummary: "{0} selected",
        .cardsCountBadge: "{0} cards",
        .categoryItemsSelectedSummary: "{0} items · {1} selected",
        .systemDefaultWithLanguage: "System Default ({0})",
        .usedPercentFullBadge: "{0}% Full",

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
        .scanStageIdleComplete: "100% local scan complete · Zero cloud uploads",
        .scanStageDemoSummary: "{0} media findings · {1} burst clusters · 100% on-device",
        .scanStageComputingDHash: "Computing 64-bit dHash perceptual fingerprints…",
        .scanStageEvaluatingSharpness: "Evaluating Laplacian edge sharpness & 4K bitrates…",
        .scanStageRankingBestShots: "Ranking Best Shots & filtering Protected Vault…",
        .scanStageNeedPermission: "Grant Photo Library access or try Demo Library",
        .scanStagePreparingPhotoKit: "Preparing on-device PhotoKit scan…",
        .scanStageAnalyzingProgress: "Analyzing {0} of {1} items on-device…",
        .scanStageAnalyzedTotal: "Analyzed {0} items locally · Nothing uploaded",

        .fallbackPhotoTitle: "iPhone Photo",
        .fallbackScreenshotTitle: "iPhone Screenshot",
        .fallbackVideoTitle: "iPhone Video Clip",
        .fallbackLivePhotoTitle: "Live Photo Capture",
        .subtitleScreenRecording: "Screen Recording · {0}",
        .subtitlePNGScreenshot: "PNG Screenshot · {0}",
        .subtitleVideoResolution: "{0} · Video",
        .subtitleSoftFocus: "Sharpness {0} / 100 · Soft focus",
        .subtitleLivePhotoResolution: "Live Photo · {0}",
        .subtitlePhotoResolutionSharpness: "{0} · Sharpness {1}",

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
        .swipeFilterRecent: "Recent",
        .swipeFilterScreenshots: "Screenshots",
        .swipeStagedAndKeptSummary: "{0} staged · {1} kept",
        .swipeRemainingInDeckSummary: "{0} remaining in deck",
        .swipeStampKeep: "KEEP",
        .swipeStampStageTrash: "STAGE TRASH",
        .keepProtectedInVaultAccessibility: "Keep Protected in Vault",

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
        .burstGroupsCountSummary: "{0} burst groups · Best Shot always kept untouched",
        .dHashThresholdBadge: "dHash ≤ 10 bits",
        .sharpnessScoreBadge: "Sharp {0}",
        .clusterWindowSeconds: "{0} burst shots · {1}s span",
        .clusterWindowMinutes: "{0} similar shots · {1}m span",
        .clusterWindowDuplicates: "{0} duplicate copies",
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
        .removeSelectedFilesDemoMessage: "Demo Mode — simulates quarantining {0} files ({1}).",
        .removeSelectedFilesLiveMessage: "{0} files ({1}) will move to local Recovery Quarantine for 1-tap restore.",
        .sha256DuplicateOfLine: "SHA-256 = {0}",
        .demoFolderDownloadsLabel: "On My iPhone / Downloads",
        .demoFolderDocumentsLabel: "On My iPhone / Documents",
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
        .calendarScanPromptBody: "Scan EventKit locally for rogue .ics subscriptions, fake security scareware alerts, and phishing domains.",
        .calendarZeroThreatsBody: "Zero rogue calendar subscriptions or phishing alerts detected.",
        .subscribedCalendarDeleteGuide: "Settings → Apps → Calendar → Calendar Accounts → Subscribed Calendars (“{0}”) → Delete Account.",
        .calendarReasonScarewareBadge: "Scareware / Phishing Text",
        .calendarReasonSuspiciousDomainBadge: "Suspicious Link Domain",
        .calendarReasonRogueSubscribedBadge: "Rogue Subscribed Calendar",
        .calendarReasonDailySpamBadge: "Daily Spam Recurrence",
        .calendarMatchedKeywordIndicator: "Matched “{0}”",
        .calendarPhishingTLDIndicator: "Phishing TLD ({0})",
        .calendarSubscribedIndicator: "Subscribed: {0}",
        .calendarDailyAlertIndicator: "High-frequency daily alert",
        .safariHygieneHeader: "Safari Web Push & Website Data Hygiene",
        .safariHygieneBody: "Stop rogue Home Screen Web Push notifications and reclaim gigabytes of cached Safari site storage.",
        .safariGuideStep1: "1. Settings → Notifications → scroll to Web Clips / Safari sites → toggle off unfamiliar domains.",
        .safariGuideStep2: "2. Settings → Apps → Safari → Clear History and Website Data (or Advanced → Website Data to prune heavy origins selectively).",
        .safariGuideStep3: "3. Settings → Apps → Safari → Pop-up Blocking & Fraudulent Website Warning → ensure both are enabled.",
        .contactsMergerHeader: "Smart Contacts Merger",
        .contactsSafetyPledge: "Mandatory Safety: Auto-saves timestamped .vcf backup before any merge or delete.",
        .backupAndMergeButton: "Backup & Merge",
        .cleanEmptyShellsButton: "Clean Empty Shells",
        .latestVcfSnapshotLabel: "Latest .vcf Recovery Snapshot",
        .contactUnnamedPlaceholder: "(Unnamed Contact)",
        .contactMergedPlaceholder: "Merged Contact",
        .contactMatchSharedPhone: "Shared phone number",
        .contactMatchSharedEmail: "Shared email address",
        .contactMatchIdenticalName: "Identical full name",
        .contactMatchDuplicateFields: "Duplicate contact fields",
        .contactIncompleteMissingName: "Missing Name",
        .contactIncompleteMissingReachability: "No Phone or Email",
        .contactClusterHeaderLine: "{0} · {1}",
        .contactClusterDetailLine: "{0} · {1} tel / {2} mail",
        .vcfBackupSummaryLine: "{0} contacts · {1}",
        .exifScrubberHeader: "EXIF / GPS Scrubber & Link Sanitizer",
        .scrubPhotoExifButton: "Scrub Photo EXIF",
        .scrubPdfButton: "Scrub PDF",
        .shareCleanButton: "Share Clean",
        .privacyTagExactGPS: "Exact GPS Coordinates",
        .privacyTagExactGPSWithSample: "Exact GPS Coordinates ({0})",
        .privacyTagExifSummary: "Camera Lens, Serial & Timestamp ({0} EXIF tags)",
        .privacyTagDeviceSummary: "iPhone Model & MakerApple Notes ({0} tags)",
        .clipboardSanitizerHeader: "Clipboard Tracking-Link Sanitizer",
        .cleanCopiedLinkButton: "Clean Copied Link",
        .wipeClipboardButton: "Wipe Clipboard",
        .removedTrackingParamsLine: "− {0}",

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
        .trendCat4KVideos: "4K Videos",
        .trendCatScreenshots: "Screenshots",
        .trendCatSimilarBursts: "Similar & Bursts",
        .trendCatLivePhotos: "Live Photos",
        .trendCatBlurryShots: "Blurry Shots",
        .trendCatDownloadsFiles: "Downloads & Files",
        .trendNoChange: "No change",
        .unmaskingSystemDataHeader: "Unmasking iOS “System Data”",
        .severityHealthyBadge: "Normal Footprint",
        .severityStagingBadge: "Heavy Staging Cache",
        .severityRunawayBadge: "System Data Bloat Detected",
        .openIOSSettingsButton: "Open iOS Settings",
        .scopeCleanableInApp: "Cleanable in App",
        .scopeRequiresIOSSettings: "Requires iOS Settings",
        .showAllSystemDataBuckets: "Show All 6 System Data Buckets",
        .showFewerBuckets: "Show Fewer Buckets",
        .sysFootprintRangeGB: "{0}–{1} GB",
        .sysCompSafariTitle: "Safari Website Data & Offline Caches",
        .sysCompSafariExplanation: "IndexedDB databases, service-worker caches, and media buffers stored by websites you visit.",
        .sysCompSafariAction: "Settings → Apps → Safari → Clear History and Website Data",
        .sysCompMessagesTitle: "Messages & Mail Indexed Attachments",
        .sysCompMessagesExplanation: "Cached videos, photos, and Spotlight indexes inside long message threads and mail accounts.",
        .sysCompMessagesAction: "Settings → General → iPhone Storage → Messages → Review Large Attachments",
        .sysCompOtaTitle: "Downloaded Pending iOS Software Updates",
        .sysCompOtaExplanation: "Staged over-the-air iOS update installers downloaded overnight waiting to be installed or deleted.",
        .sysCompOtaAction: "Settings → General → iPhone Storage → iOS Update → Delete Update (or Install)",
        .sysCompFilesTitle: "On My iPhone & Cloud Sync Staging",
        .sysCompFilesExplanation: "Forgotten Downloads archives, duplicate exports, and local cloud-drive staging files.",
        .sysCompFilesAction: "Clean directly in ClearMyiPhone → Files tab (with 1-tap Quarantine Restore)",
        .sysCompVoicesTitle: "Voices, Translation & On-Device ML Assets",
        .sysCompVoicesExplanation: "Downloaded neural voices, offline translation packs, and keyboard dictation models.",
        .sysCompVoicesAction: "Settings → General → iPhone Storage → iOS / System Voices",
        .sysCompApfsTitle: "APFS Purgeable System Caches & Logs",
        .sysCompApfsExplanation: "Streaming buffers, cloud photo derivatives, and diagnostic logs marked purgeable by APFS cache_delete.",
        .sysCompApfsAction: "Flushed automatically by iOS under storage pressure or after a full iPhone reboot",
        .sysStep1RemoveOtaAndTrash: "1. Remove Staged OTA & Empty Trash Queues: Open Settings → General → iPhone Storage to install or delete any downloaded iOS Update package, then empty Photos → Recently Deleted and Files → Recently Deleted.",
        .sysStep2PurgeSafariCaches: "2. Purge Safari Website Caches: Open Settings → Apps → Safari → Clear History and Website Data (or Advanced → Website Data) to release gigabytes of site caches.",
        .sysStep3RestartForCacheDelete: "3. Trigger APFS cache_delete Sweep: Restart your iPhone completely (power off, wait 30 seconds, power back on) so iOS flushes orphaned System Data & streaming staging logs.",
        .sysDiagRunawayHeadline: "Anomalous iOS System Data Bloat ({0})",
        .sysDiagRunawaySummary: "Your non-media system cache footprint matches the recurring iOS 17–26 runaway System Data bug (35–60 GB+ of unflushed APFS staging caches, pending OTA packages, or unemptied Recently Deleted queues).",
        .sysDiagStagingHeadline: "{0} in Unflushed APFS Purgeable Caches",
        .sysDiagStagingSummary: "iOS is holding a large queue of purgeable caches, pending OTA update files, or Recently Deleted media that has not been evicted yet.",
        .sysDiagHealthyHeadline: "System Data & APFS Caches Look Healthy",
        .sysDiagHealthySummary: "Purgeable cache ({0}) is within normal iOS operating bounds. No runaway System Data bloat detected.",
        .cleanupHistoryCardTitle: "Cleanup History, Recovery & Log (.txt)",
        .cleanupHistorySummaryLine: "{0} batches · {1} reclaimed",
        .schedulesHeader: "Scan Reminders, Low-Storage Alerts & Shortcuts",
        .scheduledReminderTitle: "Scheduled Scan Reminder (Never deletes unattended)",
        .cadenceOffTitle: "Off",
        .cadenceWeeklyTitle: "Weekly",
        .cadenceMonthlyTitle: "Monthly",
        .cadenceOffDesc: "Manual scans only — zero background notifications",
        .cadenceWeeklyDesc: "Sundays at 10:00 AM · Reminder only, never deletes unattended",
        .cadenceMonthlyDesc: "1st of each month at 10:00 AM · Reminder only, never deletes unattended",
        .lowStorageAlertTitle: "Low-Storage Alert Threshold",
        .thresholdGBLabel: "{0} GB",
        .lowStorageAlertNotificationTitle: "Low iPhone Storage ({0} Free)",
        .lowStorageAlertBodyWithReclaim: "Only {0} free (below your {1} alert). Review ~{2} ready to reclaim locally — nothing is deleted without your approval.",
        .lowStorageAlertBodyScanPrompt: "Only {0} free (below your {1} alert). Run a local Smart Scan to check photos, 4K clips, and Downloads.",
        .scheduledNotificationTitle: "ClearMyiPhone Storage Checkup",
        .scheduledNotificationBody: "Review new burst photos, 4K clips, and Downloads locally on your iPhone. Nothing is removed without your confirmation.",
        .shortcutsReadyTitle: "Apple Shortcuts, Action Button & Back Tap Ready",
        .shortcutsReadyBody: "Built-in AppIntents actions: “Check iPhone Storage Health”, “Open Swipe Declutter”, and “Find Large Videos to Compress”.",
        .thermalStateTitle: "Thermal State",
        .thermalNominalTitle: "Nominal",
        .thermalFairTitle: "Warm",
        .thermalSeriousTitle: "Elevated",
        .thermalCriticalTitle: "Critical",
        .thermalNominalDesc: "Cool & optimal for on-device photo hashing",
        .thermalFairDesc: "Slightly warm — normal background activity",
        .thermalSeriousDesc: "High thermal load — pause 4K rendering",
        .thermalCriticalDesc: "Thermal throttling active — let iPhone cool down",
        .powerBudgetTitle: "Power Budget",
        .lowPowerBadge: "Low Power",
        .fullSpeedBadge: "Full Speed",
        .lowPowerStatusBody: "Throttling perceptual batch concurrency to save battery",
        .fullSpeedStatusBody: "Hardware POPCNT dHash running at full efficiency",
        .cleanupHistorySheetTitle: "Cleanup History & Recovery",
        .cleanupLedgerEyebrow: "LOCAL CLEANUP LEDGER",
        .cleanupBatchesBadge: "{0} batches",
        .cleanupLedgerHeroBody: "reclaimed across local cleanups · Photos stay in iOS Recently Deleted for 30 days and Downloads are quarantined for 1-tap restore.",
        .exportPlainTextLogButton: "Export Plain-Text Cleanup Log (.txt)",
        .noCleanupsRecordedTitle: "No Cleanups Recorded Yet",
        .noCleanupsRecordedBody: "Every photo batch, HEVC compression, or Downloads cleanup you run is logged locally here with recovery status.",
        .exportTxtButton: "Export .txt",
        .restoreFilesButton: "Restore Files",
        .cleanupKindPhotoDeclutter: "Photo Declutter",
        .cleanupKindSwipeDeclutter: "Swipe Declutter",
        .cleanupKindVideoCompression: "HEVC Video Compression",
        .cleanupKindPhotoSqueeze: "Photo & Image Squeeze",
        .cleanupKindLiveToStill: "Live Photo → Still",
        .cleanupKindFilesCleanup: "Files & Downloads Cleanup",
        .recoveryBadgeRecentlyDeletedDaysLeft: "Recoverable in iOS Photos ({0}d left)",
        .recoveryBadgeRecentlyDeletedExpired: "30-day iOS Photos window expired",
        .recoveryBadgeQuarantinedCount: "1-Tap Restorable ({0} quarantined)",
        .recoveryBadgeRestored: "Restored to Original Location",
        .recoveryBadgeOptimizedCopySaved: "Clean Copy Saved · Original in Recently Deleted (30d)",
        .recoveryBadgeDemoSimulated: "Demo Simulated · Recoverable in Live Mode (30d)",
        .logAuditHeaderTitle: "ClearMyiPhone Local Cleanup Audit Log",
        .logAuditGeneratedLine: "Generated: {0}",
        .logAuditLifetimeReclaimedLine: "Lifetime Net Reclaimed: {0}",
        .logAuditTotalBatchesLine: "Total Batches: {0}",
        .logAuditNoEntriesLine: "No cleanup actions recorded yet.",
        .logAuditItemsAndReclaimedLine: "  Items: {0} · Reclaimed: {1}",
        .logAuditRecoveryLine: "  Recovery: {0}",
        .protectedVaultSheetTitle: "Protected Vault & Mode",
        .syntheticDemoLibraryTitle: "Synthetic Demo Library",
        .syntheticDemoLibraryBody: "Preview iPhone 16 Pro findings safely with procedural thumbnails and simulated cleanups.",
        .zeroNetworkTitle: "Zero Network · 100% On-Device",
        .zeroNetworkBody: "ClearMyiPhone contains zero analytics SDKs, zero network requests, and zero cloud photo uploads. Perceptual dHash and Laplacian blur scores run strictly in local memory.",
        .protectedExclusionsHeader: "Protected Exclusions",
        .protectedExclusionsEmptyBody: "Tap the green shield icon on any photo, burst shot, or download to permanently exclude sensitive IDs, receipts, or keepsakes from future scans.",

        .shortcutCheckStorageTitle: "Check iPhone Storage Health",
        .shortcutCheckStorageDesc: "Reads available iPhone capacity, APFS purgeable system cache, and System Data health 100% locally on-device.",
        .shortcutCheckStorageShortTitle: "Storage Health",
        .shortcutOpenSwipeTitle: "Open Swipe Declutter",
        .shortcutOpenSwipeDesc: "Opens ClearMyiPhone directly into the fast left/right Swipe Declutter photo deck.",
        .shortcutOpenSwipeShortTitle: "Swipe Declutter",
        .shortcutFindVideosTitle: "Find Large Videos to Compress",
        .shortcutFindVideosDesc: "Opens ClearMyiPhone directly into the hardware HEVC Video Compressor & Live Photo optimizer.",
        .shortcutFindVideosShortTitle: "Compress Videos",
        .shortcutStorageHealthSummary: "{0} available ({1}% full, {2} used, {3} APFS purgeable cache). {4}.",

        .toastDemoLoaded: "Demo Library loaded — removals & merges are simulated safely",
        .toastEnableNotificationsInSettings: "Enable Notifications in iOS Settings to schedule reminders",
        .toastReminderScheduled: "{0} local scan reminder scheduled",
        .toastReminderOff: "Scheduled scan reminders turned off",
        .toastLowStorageAlertSet: "Low-storage alert set to {0}",
        .toastLowStorageAlertOff: "Low-storage alert disabled",
        .toastSimulatedRestoreQuarantined: "Simulated restoring {0} quarantined files",
        .toastRestoredQuarantined: "Restored {0} quarantined files to their original folders",
        .toastSimulatedSwipeTrash: "Simulated moving {0} swiped items ({1}) to Recently Deleted",
        .toastMovedSwipeTrash: "Moved {0} swiped items to iOS Recently Deleted (30-day recovery)",
        .toastTrashCancelled: "Trash commit cancelled",
        .progressHevcEncoding: "Hardware HEVC encoding “{0}”…",
        .toastSimulatedHevcSaved: "Simulated HEVC compression: saved {0} ({1}%)",
        .toastHevcSaved: "Saved {0} ({1}%) via HEVC",
        .progressExtractingStills: "Extracting full-resolution stills from {0} Live Photos…",
        .toastSimulatedLiveToStill: "Simulated converting {0} Live Photos → Stills (saved {1})",
        .toastExtractedStills: "Extracted {0} crisp stills · Saved {1}",
        .progressSqueezingPhotos: "ImageIO squeezing {0} oversized photos…",
        .toastSimulatedPhotoSqueeze: "Simulated ImageIO squeeze: saved {0} across {1} photos",
        .toastPhotoSqueezed: "Squeezed {0} photos · Saved {1}",
        .toastPhotosAlreadyCompact: "Photos are already tightly compressed",
        .toastSimulatedFileSqueeze: "Simulated squeezing {0}: saved {1} ({2}%)",
        .toastFileSqueezed: "Squeezed {0}: saved {1} ({2}%)",
        .toastDemoCalendarScanned: "Scanned calendars locally — {0} spam threats detected",
        .toastGrantCalendarAccess: "Grant Calendar access in Settings to scan for spam invitations",
        .toastCalendarScanComplete: "Calendar scan complete · {0} spam findings",
        .toastSimulatedPurgeSpam: "Simulated removing {0} spam calendar series",
        .toastPurgedSpamEvents: "Removed {0} spam calendar events",
        .toastPurgeSpamFailed: "Failed to remove spam events: {0}",
        .toastContactsScanDemo: "Found {0} duplicate groups & {1} incomplete shells",
        .toastGrantContactsAccess: "Grant Contacts access in Settings to detect duplicates",
        .toastDemoMergedContacts: "Saved {0} & simulated merging {1} duplicate groups",
        .toastMergedContacts: "Backed up ({0} contacts) & merged {1} duplicate groups",
        .toastDemoRemovedIncompleteContacts: "Backed up .vcf & simulated removing {0} incomplete contacts",
        .toastRemovedIncompleteContacts: "Backed up .vcf & removed {0} incomplete contacts",
        .toastDemoRestoredContacts: "Simulated restoring {0} contacts from {1}",
        .toastRestoredContacts: "Restored {0} contacts from .vcf snapshot",
        .toastRestoreContactsFailed: "Restore failed: {0}",
        .toastStrippedPhotoMetadata: "Stripped GPS, EXIF & MakerApple metadata locally",
        .toastCouldNotScrubPDF: "Could not scrub PDF metadata",
        .toastStrippedPDFMetadata: "Stripped PDF Author, Creator & Producer metadata",
        .toastClipboardEmpty: "Clipboard is empty — copy a link first",
        .toastStrippedTrackingTags: "Stripped {0} tracking tags from clipboard link",
        .toastLinkAlreadyClean: "Link is already clean — zero tracking parameters found",
        .toastClipboardWiped: "Clipboard wiped clean",
        .toastProtectedInVault: "Protected “{0}” in Vault",
        .toastSimulatedMediaDeleted: "Simulated moving {0} items ({1}) to Recently Deleted",
        .toastMovedMediaToRecentlyDeleted: "Moved {0} items to iOS Recently Deleted (30-day recovery)",
        .toastCleanupCancelled: "Cleanup cancelled or declined",
        .toastSimulatedFilesQuarantined: "Simulated quarantining {0} files ({1})",
        .toastFilesQuarantined: "Quarantined {0} files ({1}) · 1-tap restorable",
        .errorImageUnreadable: "Could not decode image data for ImageIO compression.",
        .errorImageDestinationFailed: "Could not initialize ImageIO HEIC/JPEG encoder.",
        .errorImageEncodeFailed: "Failed to encode compressed HEIC/JPEG image.",
        .errorImageAlreadyOptimal: "Image is already tightly compressed — original kept untouched.",
        .errorContactsEmptyVCard: "Refusing to modify contacts without a non-empty .vcf backup snapshot.",
        .errorContactsInvalidVCard: "Backup payload did not contain a valid BEGIN:VCARD header.",
        .errorScrubImageUnreadable: "Could not decode image pixels for metadata scrubbing.",
        .errorScrubDestinationFailed: "Could not initialize clean image encoder.",
        .errorScrubFinalizeFailed: "Failed to write metadata-scrubbed image.",
        .errorScrubPDFUnreadable: "Could not open PDF document for metadata scrubbing.",
        .errorMediaAssetNotFound: "Photo Library asset could not be located.",
        .errorMediaAVAssetUnavailable: "Local video stream is unavailable offline.",
        .errorMediaExportSessionUnavailable: "Hardware HEVC encoder could not be initialized for this clip.",
        .errorMediaExportFailed: "Video compression failed: {0}",
        .errorMediaStillResourceMissing: "Could not locate full-resolution still photo resource inside Live Photo.",
        .recoveryBadgePermanentlyRemoved: "Permanently Removed",
        .errorMediaNoSavings: "This video is already compact, so the original was left as it is.",
        .scanStageAnalyzedNewest: "Analyzed the newest {0} of {1} items locally · Nothing uploaded",
        .toastFilesQuarantineFailed: "These files could not be moved, so nothing was changed.",
        .toastRestoreFailed: "These files could not be restored. Open their folder in the Files tab again, then retry.",
        .toastOriginalsKept: "Smaller copies saved. Your originals were kept, so no space was freed yet.",
        .confirmPurgeSpamTitle: "Delete {0} calendar events?",
        .confirmPurgeSpamBody: "This also deletes every future repeat. Calendar events cannot be restored from this app.",
        .confirmMergeContactsTitle: "Merge {0} groups of contacts?",
        .confirmMergeContactsBody: "A .vcf backup is saved first. Contact notes cannot be read by apps, so notes on the merged duplicates will be lost.",
        .confirmRemoveShellsTitle: "Remove {0} empty contacts?",
        .confirmRemoveShellsBody: "These cards have no phone, email, address or photo. A .vcf backup is saved first.",
        .confirmRestoreContactsTitle: "Restore missing contacts?",
        .confirmRestoreContactsBody: "Adds back the contacts from this backup that are no longer in your address book. Existing contacts stay as they are.",
        .emptyQuarantineButton: "Empty Quarantine ({0})",
        .confirmEmptyQuarantineTitle: "Permanently delete quarantined files?",
        .confirmEmptyQuarantineBody: "This frees {0}. The files cannot be restored afterwards.",
        .toastQuarantineEmptied: "Freed {0} from the quarantine"
    ]

    // MARK: - 2. Spanish (es)

    private nonisolated static let spanishTable: [L10nKey: String] = [
        .appBrandName: "ClearMyiPhone",
        .recBadge: "REC",
        .uhd4KBadge: "4K",
        .liveBadge: "Live",
        .webCalBadge: "WebCal",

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

        .percentValue: "{0}%",
        .approxValue: "~{0}",
        .positiveValue: "+{0}",
        .negativeValue: "-{0}",
        .negativePercentParen: "(-{0}%)",
        .buttonWithCount: "{0} ({1})",
        .countWithLabel: "{0} {1}",
        .pairSeparatedByDot: "{0} · {1}",
        .bulletItemLine: "• {0}",
        .beforeToAfterLine: "{0} → {1}",
        .beforeToApproxAfterPercentLine: "{0} → ~{1} (-{2}%)",
        .resolutionBeforeToApproxAfterPercentLine: "{0} · {1} → ~{2} (-{3}%)",
        .whySafeLine: "Por qué es seguro: {0}",
        .reclaimAmountLine: "Recuperar {0}",
        .selectedCountSummary: "{0} seleccionados",
        .cardsCountBadge: "{0} tarjetas",
        .categoryItemsSelectedSummary: "{0} elementos · {1} seleccionados",
        .systemDefaultWithLanguage: "Predeterminado del sistema ({0})",
        .usedPercentFullBadge: "{0}% ocupado",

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
        .scanStageIdleComplete: "Escaneo 100% local completado · Cero subidas a la nube",
        .scanStageDemoSummary: "{0} hallazgos multimedia · {1} grupos de ráfaga · 100% en el dispositivo",
        .scanStageComputingDHash: "Calculando huellas perceptuales dHash de 64 bits…",
        .scanStageEvaluatingSharpness: "Evaluando nitidez Laplaciana y tasas de bits 4K…",
        .scanStageRankingBestShots: "Clasificando mejores tomas y filtrando la Bóveda…",
        .scanStageNeedPermission: "Concede acceso a Fotos o prueba la biblioteca demo",
        .scanStagePreparingPhotoKit: "Preparando escaneo local con PhotoKit…",
        .scanStageAnalyzingProgress: "Analizando {0} de {1} elementos en el dispositivo…",
        .scanStageAnalyzedTotal: "Analizados {0} elementos localmente · Nada subido",

        .fallbackPhotoTitle: "Foto del iPhone",
        .fallbackScreenshotTitle: "Captura de pantalla",
        .fallbackVideoTitle: "Clip de video del iPhone",
        .fallbackLivePhotoTitle: "Captura Live Photo",
        .subtitleScreenRecording: "Grabación de pantalla · {0}",
        .subtitlePNGScreenshot: "Captura PNG · {0}",
        .subtitleVideoResolution: "{0} · Video",
        .subtitleSoftFocus: "Nitidez {0} / 100 · Enfoque suave",
        .subtitleLivePhotoResolution: "Live Photo · {0}",
        .subtitlePhotoResolutionSharpness: "{0} · Nitidez {1}",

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
        .swipeFilterRecent: "Recientes",
        .swipeFilterScreenshots: "Capturas",
        .swipeStagedAndKeptSummary: "{0} en cola · {1} conservadas",
        .swipeRemainingInDeckSummary: "{0} restantes en el mazo",
        .swipeStampKeep: "CONSERVAR",
        .swipeStampStageTrash: "A PAPELERA",
        .keepProtectedInVaultAccessibility: "Proteger en la Bóveda",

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
        .burstGroupsCountSummary: "{0} grupos de ráfaga · La mejor toma siempre intacta",
        .dHashThresholdBadge: "dHash ≤ 10 bits",
        .sharpnessScoreBadge: "Nitidez {0}",
        .clusterWindowSeconds: "{0} fotos en ráfaga · intervalo de {1} s",
        .clusterWindowMinutes: "{0} fotos similares · intervalo de {1} min",
        .clusterWindowDuplicates: "{0} copias duplicadas",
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
        .removeSelectedFilesDemoMessage: "Modo demo — simula enviar a cuarentena {0} archivos ({1}).",
        .removeSelectedFilesLiveMessage: "{0} archivos ({1}) se moverán a la cuarentena local para restaurar en 1 toque.",
        .sha256DuplicateOfLine: "SHA-256 = {0}",
        .demoFolderDownloadsLabel: "En mi iPhone / Descargas",
        .demoFolderDocumentsLabel: "En mi iPhone / Documentos",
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
        .calendarScanPromptBody: "Analiza EventKit localmente en busca de suscripciones .ics maliciosas, alertas engañosas y dominios de phishing.",
        .calendarZeroThreatsBody: "No se detectaron suscripciones maliciosas ni alertas de phishing.",
        .subscribedCalendarDeleteGuide: "Ajustes → Apps → Calendario → Cuentas de Calendario → Calendarios suscritos («{0}») → Eliminar cuenta.",
        .calendarReasonScarewareBadge: "Texto engañoso / phishing",
        .calendarReasonSuspiciousDomainBadge: "Dominio sospechoso",
        .calendarReasonRogueSubscribedBadge: "Suscripción maliciosa",
        .calendarReasonDailySpamBadge: "Spam diario recurrente",
        .calendarMatchedKeywordIndicator: "Coincidencia: «{0}»",
        .calendarPhishingTLDIndicator: "Dominio phishing ({0})",
        .calendarSubscribedIndicator: "Suscrito: {0}",
        .calendarDailyAlertIndicator: "Alerta diaria de alta frecuencia",
        .safariHygieneHeader: "Higiene de notificaciones y datos de Safari",
        .safariHygieneBody: "Detén notificaciones web molestas y recupera gigabytes de caché de sitios en Safari.",
        .safariGuideStep1: "1. Ajustes → Notificaciones → desplázate a Clips web / sitios de Safari → desactiva dominios desconocidos.",
        .safariGuideStep2: "2. Ajustes → Apps → Safari → Borrar historial y datos de sitios web (o Avanzado → Datos de sitios web para borrar selectivamente).",
        .safariGuideStep3: "3. Ajustes → Apps → Safari → Bloquear ventanas emergentes y Aviso de sitio web fraudulento → activa ambos.",
        .contactsMergerHeader: "Fusión inteligente de contactos",
        .contactsSafetyPledge: "Seguridad obligatoria: guarda copia .vcf antes de cualquier fusión o borrado.",
        .backupAndMergeButton: "Respaldar y fusionar",
        .cleanEmptyShellsButton: "Limpiar fichas vacías",
        .latestVcfSnapshotLabel: "Último respaldo .vcf de recuperación",
        .contactUnnamedPlaceholder: "(Contacto sin nombre)",
        .contactMergedPlaceholder: "Contacto fusionado",
        .contactMatchSharedPhone: "Mismo número de teléfono",
        .contactMatchSharedEmail: "Mismo correo electrónico",
        .contactMatchIdenticalName: "Nombre completo idéntico",
        .contactMatchDuplicateFields: "Campos de contacto duplicados",
        .contactIncompleteMissingName: "Sin nombre",
        .contactIncompleteMissingReachability: "Sin teléfono ni correo",
        .contactClusterHeaderLine: "{0} · {1}",
        .contactClusterDetailLine: "{0} · {1} tel. / {2} correo",
        .vcfBackupSummaryLine: "{0} contactos · {1}",
        .exifScrubberHeader: "Limpiador EXIF / GPS y enlaces",
        .scrubPhotoExifButton: "Limpiar EXIF de foto",
        .scrubPdfButton: "Limpiar PDF",
        .shareCleanButton: "Compartir limpio",
        .privacyTagExactGPS: "Coordenadas GPS exactas",
        .privacyTagExactGPSWithSample: "Coordenadas GPS exactas ({0})",
        .privacyTagExifSummary: "Lente, número de serie y fecha ({0} etiquetas EXIF)",
        .privacyTagDeviceSummary: "Modelo de iPhone y notas MakerApple ({0} etiquetas)",
        .clipboardSanitizerHeader: "Limpiador de enlaces del portapapeles",
        .cleanCopiedLinkButton: "Limpiar enlace copiado",
        .wipeClipboardButton: "Vaciar portapapeles",
        .removedTrackingParamsLine: "− {0}",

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
        .trendCat4KVideos: "Videos 4K",
        .trendCatScreenshots: "Capturas de pantalla",
        .trendCatSimilarBursts: "Similares y ráfagas",
        .trendCatLivePhotos: "Live Photos",
        .trendCatBlurryShots: "Fotos borrosas",
        .trendCatDownloadsFiles: "Descargas y archivos",
        .trendNoChange: "Sin cambios",
        .unmaskingSystemDataHeader: "Desglosando «Datos del sistema» de iOS",
        .severityHealthyBadge: "Uso normal",
        .severityStagingBadge: "Caché temporal alta",
        .severityRunawayBadge: "Exceso de Datos del sistema",
        .openIOSSettingsButton: "Abrir Ajustes de iOS",
        .scopeCleanableInApp: "Limpiable en la app",
        .scopeRequiresIOSSettings: "Requiere Ajustes de iOS",
        .showAllSystemDataBuckets: "Mostrar los 6 componentes de Datos del sistema",
        .showFewerBuckets: "Mostrar menos componentes",
        .sysFootprintRangeGB: "{0}–{1} GB",
        .sysCompSafariTitle: "Datos de sitios web y caché de Safari",
        .sysCompSafariExplanation: "Bases IndexedDB, cachés de service workers y búferes multimedia guardados por los sitios visitados.",
        .sysCompSafariAction: "Ajustes → Apps → Safari → Borrar historial y datos de sitios web",
        .sysCompMessagesTitle: "Adjuntos indexados de Mensajes y Mail",
        .sysCompMessagesExplanation: "Videos, fotos e índices de Spotlight almacenados en conversaciones largas y cuentas de correo.",
        .sysCompMessagesAction: "Ajustes → General → Almacenamiento del iPhone → Mensajes → Revisar archivos grandes",
        .sysCompOtaTitle: "Actualizaciones de iOS descargadas pendientes",
        .sysCompOtaExplanation: "Instaladores de actualización de iOS descargados en segundo plano a la espera de instalarse o eliminarse.",
        .sysCompOtaAction: "Ajustes → General → Almacenamiento del iPhone → Actualización de iOS → Eliminar actualización",
        .sysCompFilesTitle: "En mi iPhone y archivos temporales de sincronización",
        .sysCompFilesExplanation: "Archivos olvidados en Descargas, exportaciones duplicadas y archivos temporales locales.",
        .sysCompFilesAction: "Límpialo directamente en ClearMyiPhone → pestaña Archivos (con restauración en 1 toque)",
        .sysCompVoicesTitle: "Voces, traducción y modelos ML locales",
        .sysCompVoicesExplanation: "Voces neuronales descargadas, paquetes de traducción sin conexión y modelos de dictado.",
        .sysCompVoicesAction: "Ajustes → General → Almacenamiento del iPhone → Voces del sistema",
        .sysCompApfsTitle: "Cachés purgables del sistema APFS y registros",
        .sysCompApfsExplanation: "Búferes de streaming, miniaturas derivadas y registros marcados como purgables por APFS cache_delete.",
        .sysCompApfsAction: "iOS los libera automáticamente bajo presión de espacio o tras reiniciar el iPhone",
        .sysStep1RemoveOtaAndTrash: "1. Elimina actualizaciones OTA y vacía papeleras: ve a Ajustes → General → Almacenamiento del iPhone para borrar instaladores pendientes y vacía Fotos → Eliminado y Archivos → Eliminado.",
        .sysStep2PurgeSafariCaches: "2. Limpia la caché de Safari: abre Ajustes → Apps → Safari → Borrar historial y datos de sitios web para liberar varios gigabytes.",
        .sysStep3RestartForCacheDelete: "3. Ejecuta limpieza APFS cache_delete: apaga el iPhone por completo, espera 30 segundos y vuelve a encenderlo para purgar cachés huérfanas de Datos del sistema.",
        .sysDiagRunawayHeadline: "Exceso anómalo de Datos del sistema ({0})",
        .sysDiagRunawaySummary: "La huella de caché del sistema coincide con el error recurrente de acumulación de Datos del sistema en iOS 17–26 (35–60 GB+ de cachés APFS sin purgar, paquetes OTA o colas de Eliminado).",
        .sysDiagStagingHeadline: "{0} en cachés purgables APFS sin liberar",
        .sysDiagStagingSummary: "iOS retiene una cola grande de cachés purgables, actualizaciones OTA pendientes o archivos en Eliminado aún no liberados.",
        .sysDiagHealthyHeadline: "Datos del sistema y cachés APFS saludables",
        .sysDiagHealthySummary: "La caché purgable ({0}) está dentro del rango normal de iOS. No se detectó acumulación anómala.",
        .cleanupHistoryCardTitle: "Historial de limpieza, recuperación y registro (.txt)",
        .cleanupHistorySummaryLine: "{0} lotes · {1} recuperados",
        .schedulesHeader: "Recordatorios, alertas de espacio y Atajos",
        .scheduledReminderTitle: "Recordatorio programado (nunca borra sin permiso)",
        .cadenceOffTitle: "No",
        .cadenceWeeklyTitle: "Semanal",
        .cadenceMonthlyTitle: "Mensual",
        .cadenceOffDesc: "Solo escaneos manuales — sin notificaciones en segundo plano",
        .cadenceWeeklyDesc: "Domingos a las 10:00 · Solo recordatorio, nunca borra sin permiso",
        .cadenceMonthlyDesc: "Día 1 de cada mes a las 10:00 · Solo recordatorio, nunca borra sin permiso",
        .lowStorageAlertTitle: "Umbral de alerta de poco espacio",
        .thresholdGBLabel: "{0} GB",
        .lowStorageAlertNotificationTitle: "Poco espacio en el iPhone ({0} libres)",
        .lowStorageAlertBodyWithReclaim: "Solo quedan {0} libres (por debajo de tu alerta de {1}). Revisa ~{2} recuperables localmente; nada se borra sin tu aprobación.",
        .lowStorageAlertBodyScanPrompt: "Solo quedan {0} libres (por debajo de tu alerta de {1}). Ejecuta un escaneo inteligente local para revisar fotos, videos 4K y Descargas.",
        .scheduledNotificationTitle: "Revisión de espacio de ClearMyiPhone",
        .scheduledNotificationBody: "Revisa nuevas ráfagas, videos 4K y Descargas localmente en tu iPhone. Nada se elimina sin tu confirmación.",
        .shortcutsReadyTitle: "Listo para Atajos de Apple y Botón de acción",
        .shortcutsReadyBody: "Acciones integradas para Atajos: «Comprobar salud de almacenamiento», «Abrir limpieza por gestos» y «Buscar videos grandes para comprimir».",
        .thermalStateTitle: "Estado térmico",
        .thermalNominalTitle: "Óptimo",
        .thermalFairTitle: "Templado",
        .thermalSeriousTitle: "Elevado",
        .thermalCriticalTitle: "Crítico",
        .thermalNominalDesc: "Fresco y óptimo para análisis local de fotos",
        .thermalFairDesc: "Ligeramente templado — actividad normal",
        .thermalSeriousDesc: "Carga térmica alta — pausa compresión 4K",
        .thermalCriticalDesc: "Limitación térmica activa — deja enfriar el iPhone",
        .powerBudgetTitle: "Consumo y energía",
        .lowPowerBadge: "Bajo consumo",
        .fullSpeedBadge: "Máxima velocidad",
        .lowPowerStatusBody: "Limitando concurrencia por lotes para ahorrar batería",
        .fullSpeedStatusBody: "dHash POPCNT por hardware a máxima eficiencia",
        .cleanupHistorySheetTitle: "Historial y recuperación",
        .cleanupLedgerEyebrow: "REGISTRO LOCAL DE LIMPIEZA",
        .cleanupBatchesBadge: "{0} lotes",
        .cleanupLedgerHeroBody: "recuperados en limpiezas locales · Las fotos permanecen 30 días en Eliminado de iOS y las descargas quedan en cuarentena para restaurar en 1 toque.",
        .exportPlainTextLogButton: "Exportar registro de limpieza (.txt)",
        .noCleanupsRecordedTitle: "Aún no hay limpiezas registradas",
        .noCleanupsRecordedBody: "Cada lote de fotos, compresión HEVC o limpieza de Descargas se registra aquí localmente con su estado de recuperación.",
        .exportTxtButton: "Exportar .txt",
        .restoreFilesButton: "Restaurar archivos",
        .cleanupKindPhotoDeclutter: "Limpieza de fotos",
        .cleanupKindSwipeDeclutter: "Limpieza por gestos",
        .cleanupKindVideoCompression: "Compresión de video HEVC",
        .cleanupKindPhotoSqueeze: "Reducción de fotos e imágenes",
        .cleanupKindLiveToStill: "Live Photo → Fija",
        .cleanupKindFilesCleanup: "Limpieza de archivos y descargas",
        .recoveryBadgeRecentlyDeletedDaysLeft: "Recuperable en Fotos de iOS ({0} d restantes)",
        .recoveryBadgeRecentlyDeletedExpired: "Plazo de 30 días en Fotos expirado",
        .recoveryBadgeQuarantinedCount: "Restaurable en 1 toque ({0} en cuarentena)",
        .recoveryBadgeRestored: "Restaurado en su ubicación original",
        .recoveryBadgeOptimizedCopySaved: "Copia optimizada guardada · Original en Eliminado (30 d)",
        .recoveryBadgeDemoSimulated: "Simulación demo · Recuperable en modo real (30 d)",
        .logAuditHeaderTitle: "Registro local de auditoría de limpieza de ClearMyiPhone",
        .logAuditGeneratedLine: "Generado: {0}",
        .logAuditLifetimeReclaimedLine: "Total neto recuperado: {0}",
        .logAuditTotalBatchesLine: "Total de lotes: {0}",
        .logAuditNoEntriesLine: "Aún no hay acciones de limpieza registradas.",
        .logAuditItemsAndReclaimedLine: "  Elementos: {0} · Recuperado: {1}",
        .logAuditRecoveryLine: "  Recuperación: {0}",
        .protectedVaultSheetTitle: "Bóveda protegida y modo",
        .syntheticDemoLibraryTitle: "Biblioteca demo sintética",
        .syntheticDemoLibraryBody: "Explora hallazgos de demostración de un iPhone 16 Pro con miniaturas generadas y limpiezas simuladas.",
        .zeroNetworkTitle: "Cero red · 100% en el dispositivo",
        .zeroNetworkBody: "ClearMyiPhone no incluye SDK de analítica, peticiones de red ni subidas de fotos a la nube. El cálculo de dHash perceptual y nitidez Laplaciana se ejecuta exclusivamente en la memoria local.",
        .protectedExclusionsHeader: "Exclusiones protegidas",
        .protectedExclusionsEmptyBody: "Toca el escudo verde en cualquier foto, ráfaga o descarga para excluir permanentemente documentos, recibos o recuerdos de futuros escaneos.",

        .shortcutCheckStorageTitle: "Comprobar salud de almacenamiento del iPhone",
        .shortcutCheckStorageDesc: "Lee la capacidad libre del iPhone, la caché purgable APFS y el estado de Datos del sistema 100% en el dispositivo.",
        .shortcutCheckStorageShortTitle: "Salud de almacenamiento",
        .shortcutOpenSwipeTitle: "Abrir limpieza por gestos",
        .shortcutOpenSwipeDesc: "Abre ClearMyiPhone directamente en el mazo rápido de fotos por gestos izquierda/derecha.",
        .shortcutOpenSwipeShortTitle: "Limpieza por gestos",
        .shortcutFindVideosTitle: "Buscar videos grandes para comprimir",
        .shortcutFindVideosDesc: "Abre ClearMyiPhone directamente en el compresor HEVC por hardware y optimizador de Live Photos.",
        .shortcutFindVideosShortTitle: "Comprimir videos",
        .shortcutStorageHealthSummary: "{0} disponibles ({1}% ocupado, {2} usados, {3} caché APFS purgable). {4}.",

        .toastDemoLoaded: "Biblioteca demo cargada — las limpiezas y fusiones se simulan de forma segura",
        .toastEnableNotificationsInSettings: "Activa las notificaciones en Ajustes de iOS para programar recordatorios",
        .toastReminderScheduled: "Recordatorio local ({0}) programado",
        .toastReminderOff: "Recordatorios programados desactivados",
        .toastLowStorageAlertSet: "Alerta de poco espacio ajustada a {0}",
        .toastLowStorageAlertOff: "Alerta de poco espacio desactivada",
        .toastSimulatedRestoreQuarantined: "Restauración simulada de {0} archivos en cuarentena",
        .toastRestoredQuarantined: "Se restauraron {0} archivos a sus carpetas originales",
        .toastSimulatedSwipeTrash: "Simulado el envío de {0} elementos ({1}) a Eliminado",
        .toastMovedSwipeTrash: "Se movieron {0} elementos a Eliminado de iOS (30 días para recuperar)",
        .toastTrashCancelled: "Envío a papelera cancelado",
        .progressHevcEncoding: "Codificando en HEVC por hardware «{0}»…",
        .toastSimulatedHevcSaved: "Compresión HEVC simulada: ahorrados {0} ({1}%)",
        .toastHevcSaved: "Ahorrados {0} ({1}%) mediante HEVC",
        .progressExtractingStills: "Extrayendo fotos fijas de {0} Live Photos…",
        .toastSimulatedLiveToStill: "Conversión simulada de {0} Live Photos → Fijas (ahorro {1})",
        .toastExtractedStills: "Extraídas {0} fotos fijas · Ahorro de {1}",
        .progressSqueezingPhotos: "Comprimiendo {0} fotos pesadas con ImageIO…",
        .toastSimulatedPhotoSqueeze: "Reducción ImageIO simulada: ahorrados {0} en {1} fotos",
        .toastPhotoSqueezed: "Reducidas {0} fotos · Ahorro de {1}",
        .toastPhotosAlreadyCompact: "Las fotos ya están comprimidas de forma óptima",
        .toastSimulatedFileSqueeze: "Reducción simulada de {0}: ahorro de {1} ({2}%)",
        .toastFileSqueezed: "Reducido {0}: ahorro de {1} ({2}%)",
        .toastDemoCalendarScanned: "Calendarios escaneados localmente — {0} amenazas spam detectadas",
        .toastGrantCalendarAccess: "Permite el acceso al Calendario en Ajustes para detectar spam",
        .toastCalendarScanComplete: "Escaneo de calendario completado · {0} hallazgos spam",
        .toastSimulatedPurgeSpam: "Eliminación simulada de {0} eventos spam",
        .toastPurgedSpamEvents: "Eliminados {0} eventos spam del calendario",
        .toastPurgeSpamFailed: "Error al eliminar eventos spam: {0}",
        .toastContactsScanDemo: "Detectados {0} grupos duplicados y {1} fichas incompletas",
        .toastGrantContactsAccess: "Permite el acceso a Contactos en Ajustes para buscar duplicados",
        .toastDemoMergedContacts: "Guardado {0} y fusión simulada de {1} grupos duplicados",
        .toastMergedContacts: "Respaldo creado ({0} contactos) y {1} grupos fusionados",
        .toastDemoRemovedIncompleteContacts: "Respaldo .vcf guardado y eliminación simulada de {0} fichas incompletas",
        .toastRemovedIncompleteContacts: "Respaldo .vcf guardado y {0} fichas incompletas eliminadas",
        .toastDemoRestoredContacts: "Restauración simulada de {0} contactos desde {1}",
        .toastRestoredContacts: "Restaurados {0} contactos desde copia .vcf",
        .toastRestoreContactsFailed: "Error al restaurar: {0}",
        .toastStrippedPhotoMetadata: "Metadatos GPS, EXIF y MakerApple eliminados localmente",
        .toastCouldNotScrubPDF: "No se pudieron limpiar los metadatos del PDF",
        .toastStrippedPDFMetadata: "Metadatos de autor y creador eliminados del PDF",
        .toastClipboardEmpty: "El portapapeles está vacío — copia un enlace primero",
        .toastStrippedTrackingTags: "Eliminados {0} parámetros de rastreo del enlace",
        .toastLinkAlreadyClean: "El enlace ya está limpio — sin parámetros de rastreo",
        .toastClipboardWiped: "Portapapeles vaciado",
        .toastProtectedInVault: "«{0}» protegido en la Bóveda",
        .toastSimulatedMediaDeleted: "Simulado el envío de {0} elementos ({1}) a Eliminado",
        .toastMovedMediaToRecentlyDeleted: "Se movieron {0} elementos a Eliminado de iOS (30 días para recuperar)",
        .toastCleanupCancelled: "Limpieza cancelada",
        .toastSimulatedFilesQuarantined: "Simulada la cuarentena de {0} archivos ({1})",
        .toastFilesQuarantined: "{0} archivos ({1}) en cuarentena · restaurables en 1 toque",
        .errorImageUnreadable: "No se pudieron decodificar los datos de imagen para ImageIO.",
        .errorImageDestinationFailed: "No se pudo inicializar el codificador HEIC/JPEG de ImageIO.",
        .errorImageEncodeFailed: "Error al codificar la imagen comprimida HEIC/JPEG.",
        .errorImageAlreadyOptimal: "La imagen ya está comprimida al máximo — se conserva el original.",
        .errorContactsEmptyVCard: "No se modificarán contactos sin una copia .vcf válida.",
        .errorContactsInvalidVCard: "El respaldo no contiene una cabecera BEGIN:VCARD válida.",
        .errorScrubImageUnreadable: "No se pudieron leer los píxeles para limpiar metadatos.",
        .errorScrubDestinationFailed: "No se pudo inicializar el codificador de imagen limpia.",
        .errorScrubFinalizeFailed: "Error al guardar la imagen sin metadatos.",
        .errorScrubPDFUnreadable: "No se pudo abrir el documento PDF para limpiar metadatos.",
        .errorMediaAssetNotFound: "No se encontró el elemento en la fototeca.",
        .errorMediaAVAssetUnavailable: "El flujo de video local no está disponible sin conexión.",
        .errorMediaExportSessionUnavailable: "No se pudo iniciar el codificador HEVC por hardware.",
        .errorMediaExportFailed: "Falló la compresión de video: {0}",
        .errorMediaStillResourceMissing: "No se encontró la imagen fija de máxima resolución en la Live Photo.",
        .recoveryBadgePermanentlyRemoved: "Eliminado definitivamente",
        .errorMediaNoSavings: "Este video ya es compacto, así que el original no se ha modificado.",
        .scanStageAnalyzedNewest: "Analizados los {0} elementos más recientes de {1} localmente · Nada subido",
        .toastFilesQuarantineFailed: "No se pudieron mover estos archivos, así que no se cambió nada.",
        .toastRestoreFailed: "No se pudieron restaurar estos archivos. Vuelve a abrir su carpeta en la pestaña Archivos e inténtalo de nuevo.",
        .toastOriginalsKept: "Copias más pequeñas guardadas. Se conservaron los originales, así que aún no se liberó espacio.",
        .confirmPurgeSpamTitle: "¿Eliminar {0} eventos del calendario?",
        .confirmPurgeSpamBody: "También se eliminan todas las repeticiones futuras. Esta app no puede restaurar eventos del calendario.",
        .confirmMergeContactsTitle: "¿Fusionar {0} grupos de contactos?",
        .confirmMergeContactsBody: "Primero se guarda una copia .vcf. Las apps no pueden leer las notas de los contactos, así que se perderán las notas de los duplicados fusionados.",
        .confirmRemoveShellsTitle: "¿Eliminar {0} contactos vacíos?",
        .confirmRemoveShellsBody: "Estas fichas no tienen teléfono, correo, dirección ni foto. Primero se guarda una copia .vcf.",
        .confirmRestoreContactsTitle: "¿Restaurar los contactos que faltan?",
        .confirmRestoreContactsBody: "Añade los contactos de esta copia que ya no están en tu agenda. Los contactos existentes no cambian.",
        .emptyQuarantineButton: "Vaciar cuarentena ({0})",
        .confirmEmptyQuarantineTitle: "¿Eliminar definitivamente los archivos en cuarentena?",
        .confirmEmptyQuarantineBody: "Esto libera {0}. Después no se podrán restaurar los archivos.",
        .toastQuarantineEmptied: "Se liberaron {0} de la cuarentena"
    ]

    // MARK: - 3. German (de)

    private nonisolated static let germanTable: [L10nKey: String] = [
        .appBrandName: "ClearMyiPhone",
        .recBadge: "REC",
        .uhd4KBadge: "4K",
        .liveBadge: "Live",
        .webCalBadge: "WebCal",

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

        .percentValue: "{0} %",
        .approxValue: "~{0}",
        .positiveValue: "+{0}",
        .negativeValue: "-{0}",
        .negativePercentParen: "(-{0} %)",
        .buttonWithCount: "{0} ({1})",
        .countWithLabel: "{0} {1}",
        .pairSeparatedByDot: "{0} · {1}",
        .bulletItemLine: "• {0}",
        .beforeToAfterLine: "{0} → {1}",
        .beforeToApproxAfterPercentLine: "{0} → ~{1} (-{2} %)",
        .resolutionBeforeToApproxAfterPercentLine: "{0} · {1} → ~{2} (-{3} %)",
        .whySafeLine: "Warum sicher: {0}",
        .reclaimAmountLine: "{0} freigeben",
        .selectedCountSummary: "{0} ausgewählt",
        .cardsCountBadge: "{0} Karten",
        .categoryItemsSelectedSummary: "{0} Elemente · {1} ausgewählt",
        .systemDefaultWithLanguage: "Systemstandard ({0})",
        .usedPercentFullBadge: "{0} % belegt",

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
        .scanStageIdleComplete: "100 % lokaler Scan abgeschlossen · Keine Cloud-Uploads",
        .scanStageDemoSummary: "{0} Medienfunde · {1} Seriengruppen · 100 % auf dem Gerät",
        .scanStageComputingDHash: "Berechne perzeptuelle 64-Bit-dHash-Signaturen…",
        .scanStageEvaluatingSharpness: "Prüfe Laplace-Kantenschärfe & 4K-Bitraten…",
        .scanStageRankingBestShots: "Bewerte beste Treffer & filtere geschützten Tresor…",
        .scanStageNeedPermission: "Fotomediathek-Zugriff erlauben oder Demo-Mediathek testen",
        .scanStagePreparingPhotoKit: "Bereite lokalen PhotoKit-Scan vor…",
        .scanStageAnalyzingProgress: "Analysiere {0} von {1} Elementen lokal…",
        .scanStageAnalyzedTotal: "{0} Elemente lokal analysiert · Nichts hochgeladen",

        .fallbackPhotoTitle: "iPhone-Foto",
        .fallbackScreenshotTitle: "iPhone-Bildschirmfoto",
        .fallbackVideoTitle: "iPhone-Videoclip",
        .fallbackLivePhotoTitle: "Live-Photo-Aufnahme",
        .subtitleScreenRecording: "Bildschirmaufnahme · {0}",
        .subtitlePNGScreenshot: "PNG-Bildschirmfoto · {0}",
        .subtitleVideoResolution: "{0} · Video",
        .subtitleSoftFocus: "Schärfe {0} / 100 · Weicher Fokus",
        .subtitleLivePhotoResolution: "Live Photo · {0}",
        .subtitlePhotoResolutionSharpness: "{0} · Schärfe {1}",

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
        .swipeFilterRecent: "Neueste",
        .swipeFilterScreenshots: "Screenshots",
        .swipeStagedAndKeptSummary: "{0} vorgemerkt · {1} behalten",
        .swipeRemainingInDeckSummary: "{0} im Stapel übrig",
        .swipeStampKeep: "BEHALTEN",
        .swipeStampStageTrash: "VORMERKEN",
        .keepProtectedInVaultAccessibility: "Im Tresor schützen",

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
        .burstGroupsCountSummary: "{0} Seriengruppen · Bester Treffer bleibt unberührt",
        .dHashThresholdBadge: "dHash ≤ 10 Bit",
        .sharpnessScoreBadge: "Schärfe {0}",
        .clusterWindowSeconds: "{0} Serienbilder · {1} Sek. Abstand",
        .clusterWindowMinutes: "{0} ähnliche Fotos · {1} Min. Abstand",
        .clusterWindowDuplicates: "{0} doppelte Kopien",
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
        .removeSelectedFilesDemoMessage: "Demo-Modus — simuliert Quarantäne für {0} Dateien ({1}).",
        .removeSelectedFilesLiveMessage: "{0} Dateien ({1}) werden zur 1-Tipp-Wiederherstellung in die lokale Quarantäne verschoben.",
        .sha256DuplicateOfLine: "SHA-256 = {0}",
        .demoFolderDownloadsLabel: "Auf meinem iPhone / Downloads",
        .demoFolderDocumentsLabel: "Auf meinem iPhone / Dokumente",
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
        .calendarScanPromptBody: "EventKit lokal auf unseriöse .ics-Abos, gefälschte Sicherheitswarnungen und Phishing-Domains prüfen.",
        .calendarZeroThreatsBody: "Keine unseriösen Kalenderabos oder Phishing-Warnungen gefunden.",
        .subscribedCalendarDeleteGuide: "Einstellungen → Apps → Kalender → Kalender-Accounts → Abonnierte Kalender („{0}“) → Account löschen.",
        .calendarReasonScarewareBadge: "Betrugs- / Phishing-Text",
        .calendarReasonSuspiciousDomainBadge: "Verdächtige Link-Domain",
        .calendarReasonRogueSubscribedBadge: "Unseriöses Kalenderabo",
        .calendarReasonDailySpamBadge: "Täglicher Spam-Termin",
        .calendarMatchedKeywordIndicator: "Treffer: „{0}“",
        .calendarPhishingTLDIndicator: "Phishing-Domain ({0})",
        .calendarSubscribedIndicator: "Abonniert: {0}",
        .calendarDailyAlertIndicator: "Hochfrequente tägliche Warnung",
        .safariHygieneHeader: "Safari-Web-Push- & Website-Daten-Hygiene",
        .safariHygieneBody: "Unerwünschte Web-Push-Mitteilungen stoppen und Gigabyte an Safari-Cache freigeben.",
        .safariGuideStep1: "1. Einstellungen → Mitteilungen → zu Web-Clips / Safari-Websites scrollen → unbekannte Domains deaktivieren.",
        .safariGuideStep2: "2. Einstellungen → Apps → Safari → Verlauf und Websitedaten löschen (oder Erweitert → Websitedaten zum gezielten Bereinigen).",
        .safariGuideStep3: "3. Einstellungen → Apps → Safari → Pop-ups blockieren & Warnung vor betrügerischen Websites → beides aktivieren.",
        .contactsMergerHeader: "Intelligente Kontaktzusammenführung",
        .contactsSafetyPledge: "Pflichtschutz: Speichert automatisch ein .vcf-Backup vor jedem Zusammenführen oder Löschen.",
        .backupAndMergeButton: "Sichern & zusammenführen",
        .cleanEmptyShellsButton: "Leere Einträge bereinigen",
        .latestVcfSnapshotLabel: "Letztes .vcf-Sicherungsarchiv",
        .contactUnnamedPlaceholder: "(Unbenannter Kontakt)",
        .contactMergedPlaceholder: "Zusammengeführter Kontakt",
        .contactMatchSharedPhone: "Gleiche Telefonnummer",
        .contactMatchSharedEmail: "Gleiche E-Mail-Adresse",
        .contactMatchIdenticalName: "Identischer vollständiger Name",
        .contactMatchDuplicateFields: "Doppelte Kontaktfelder",
        .contactIncompleteMissingName: "Name fehlt",
        .contactIncompleteMissingReachability: "Keine Nummer oder E-Mail",
        .contactClusterHeaderLine: "{0} · {1}",
        .contactClusterDetailLine: "{0} · {1} Tel. / {2} Mail",
        .vcfBackupSummaryLine: "{0} Kontakte · {1}",
        .exifScrubberHeader: "EXIF-/GPS-Bereiniger & Link-Sanitizer",
        .scrubPhotoExifButton: "Foto-EXIF entfernen",
        .scrubPdfButton: "PDF bereinigen",
        .shareCleanButton: "Bereinigt teilen",
        .privacyTagExactGPS: "Exakte GPS-Koordinaten",
        .privacyTagExactGPSWithSample: "Exakte GPS-Koordinaten ({0})",
        .privacyTagExifSummary: "Objektiv, Seriennr. & Zeitstempel ({0} EXIF-Felder)",
        .privacyTagDeviceSummary: "iPhone-Modell & MakerApple-Daten ({0} Felder)",
        .clipboardSanitizerHeader: "Tracking-Link-Bereiniger (Zwischenablage)",
        .cleanCopiedLinkButton: "Kopierten Link säubern",
        .wipeClipboardButton: "Zwischenablage leeren",
        .removedTrackingParamsLine: "− {0}",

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
        .trendCat4KVideos: "4K-Videos",
        .trendCatScreenshots: "Bildschirmfotos",
        .trendCatSimilarBursts: "Ähnliche & Serien",
        .trendCatLivePhotos: "Live Photos",
        .trendCatBlurryShots: "Unscharfe Fotos",
        .trendCatDownloadsFiles: "Downloads & Dateien",
        .trendNoChange: "Keine Änderung",
        .unmaskingSystemDataHeader: "iOS „Systemdaten“ entschlüsselt",
        .severityHealthyBadge: "Normaler Umfang",
        .severityStagingBadge: "Hoher Staging-Cache",
        .severityRunawayBadge: "Systemdaten-Aufblähung erkannt",
        .openIOSSettingsButton: "iOS-Einstellungen öffnen",
        .scopeCleanableInApp: "In App bereinigbar",
        .scopeRequiresIOSSettings: "Über iOS-Einstellungen",
        .showAllSystemDataBuckets: "Alle 6 Systemdaten-Bereiche anzeigen",
        .showFewerBuckets: "Weniger Bereiche anzeigen",
        .sysFootprintRangeGB: "{0}–{1} GB",
        .sysCompSafariTitle: "Safari-Websitedaten & Offline-Caches",
        .sysCompSafariExplanation: "IndexedDB-Datenbanken, Service-Worker-Caches und Medienpuffer besuchter Websites.",
        .sysCompSafariAction: "Einstellungen → Apps → Safari → Verlauf und Websitedaten löschen",
        .sysCompMessagesTitle: "Indizierte Anhänge in Nachrichten & Mail",
        .sysCompMessagesExplanation: "Zwischengespeicherte Videos, Fotos und Spotlight-Indizes in langen Chatverläufen und Postfächern.",
        .sysCompMessagesAction: "Einstellungen → Allgemein → iPhone-Speicher → Nachrichten → Große Anhänge prüfen",
        .sysCompOtaTitle: "Heruntergeladene ausstehende iOS-Updates",
        .sysCompOtaExplanation: "Nachts geladene iOS-Update-Pakete, die auf Installation oder Löschung warten.",
        .sysCompOtaAction: "Einstellungen → Allgemein → iPhone-Speicher → iOS-Update → Update löschen",
        .sysCompFilesTitle: "Auf meinem iPhone & Cloud-Sync-Zwischenspeicher",
        .sysCompFilesExplanation: "Vergessene Download-Archive, doppelte Exporte und lokale Synchronisationsdateien.",
        .sysCompFilesAction: "Direkt in ClearMyiPhone → Tab „Dateien“ bereinigen (mit 1-Tipp-Wiederherstellung)",
        .sysCompVoicesTitle: "Stimmen, Übersetzung & lokale ML-Modelle",
        .sysCompVoicesExplanation: "Geladene Sprachstimmen, Offline-Übersetzungspakete und Diktiermodelle.",
        .sysCompVoicesAction: "Einstellungen → Allgemein → iPhone-Speicher → Systemstimmen",
        .sysCompApfsTitle: "Löschbare APFS-Systemcaches & Protokolle",
        .sysCompApfsExplanation: "Streaming-Puffer, Foto-Vorschauen und Diagnoseprotokolle, die APFS cache_delete freigeben kann.",
        .sysCompApfsAction: "Wird von iOS bei Speicherdruck oder nach einem kompletten Neustart geleert",
        .sysStep1RemoveOtaAndTrash: "1. OTA-Pakete & Papierkörbe leeren: Unter Einstellungen → Allgemein → iPhone-Speicher geladene iOS-Updates löschen und Fotos → Zuletzt gelöscht sowie Dateien → Zuletzt gelöscht leeren.",
        .sysStep2PurgeSafariCaches: "2. Safari-Website-Caches löschen: Einstellungen → Apps → Safari → Verlauf und Websitedaten löschen, um mehrere Gigabyte freizugeben.",
        .sysStep3RestartForCacheDelete: "3. APFS-cache_delete auslösen: iPhone vollständig neu starten (ausschalten, 30 Sekunden warten, einschalten), damit verwaiste Systemdaten-Caches bereinigt werden.",
        .sysDiagRunawayHeadline: "Ungewöhnliche iOS-Systemdaten-Aufblähung ({0})",
        .sysDiagRunawaySummary: "Dein Systemcache-Umfang entspricht dem bekannten iOS-17–26-Systemdaten-Fehler (35–60 GB+ nicht geleerte APFS-Staging-Caches, OTA-Pakete oder Zuletzt-gelöscht-Warteschlangen).",
        .sysDiagStagingHeadline: "{0} in ungeleerten löschbaren APFS-Caches",
        .sysDiagStagingSummary: "iOS hält große Mengen an löschbaren Caches, OTA-Update-Dateien oder gelöschten Medien zurück, die noch nicht freigegeben wurden.",
        .sysDiagHealthyHeadline: "Systemdaten & APFS-Caches im grünen Bereich",
        .sysDiagHealthySummary: "Der löschbare Cache ({0}) liegt im normalen iOS-Bereich. Keine Systemdaten-Aufblähung erkannt.",
        .cleanupHistoryCardTitle: "Bereinigungsverlauf, Wiederherstellung & Log (.txt)",
        .cleanupHistorySummaryLine: "{0} Vorgänge · {1} freigegeben",
        .schedulesHeader: "Scan-Erinnerungen, Speicherwarnungen & Kurzbefehle",
        .scheduledReminderTitle: "Geplante Scan-Erinnerung (löscht nie unbeaufsichtigt)",
        .cadenceOffTitle: "Aus",
        .cadenceWeeklyTitle: "Wöchentlich",
        .cadenceMonthlyTitle: "Monatlich",
        .cadenceOffDesc: "Nur manuelle Scans — keine Hintergrundmitteilungen",
        .cadenceWeeklyDesc: "Sonntags um 10:00 Uhr · Nur Erinnerung, löscht nie unbeaufsichtigt",
        .cadenceMonthlyDesc: "Am 1. jedes Monats um 10:00 Uhr · Nur Erinnerung, löscht nie unbeaufsichtigt",
        .lowStorageAlertTitle: "Warnschwelle bei wenig Speicher",
        .thresholdGBLabel: "{0} GB",
        .lowStorageAlertNotificationTitle: "Wenig iPhone-Speicher ({0} frei)",
        .lowStorageAlertBodyWithReclaim: "Nur noch {0} frei (unter deiner {1}-Warnung). Prüfe ~{2} lokal freigebbaren Speicher — nichts wird ohne deine Zustimmung gelöscht.",
        .lowStorageAlertBodyScanPrompt: "Nur noch {0} frei (unter deiner {1}-Warnung). Starte einen lokalen Smart-Scan für Fotos, 4K-Clips und Downloads.",
        .scheduledNotificationTitle: "ClearMyiPhone Speicher-Check",
        .scheduledNotificationBody: "Prüfe neue Serienfotos, 4K-Clips und Downloads lokal auf deinem iPhone. Nichts wird ohne Bestätigung entfernt.",
        .shortcutsReadyTitle: "Bereit für Apple Kurzbefehle & Aktionstaste",
        .shortcutsReadyBody: "Integrierte Kurzbefehle: „iPhone-Speicherzustand prüfen“, „Swipe-Aufräumen öffnen“ und „Große Videos zum Komprimieren finden“.",
        .thermalStateTitle: "Wärmezustand",
        .thermalNominalTitle: "Optimal",
        .thermalFairTitle: "Warm",
        .thermalSeriousTitle: "Erhöht",
        .thermalCriticalTitle: "Kritisch",
        .thermalNominalDesc: "Kühl & optimal für lokale Foto-Analyse",
        .thermalFairDesc: "Leicht erwärmt — normale Hintergrundaktivität",
        .thermalSeriousDesc: "Hohe Wärmelast — 4K-Kodierung pausieren",
        .thermalCriticalDesc: "Thermische Drosselung aktiv — iPhone abkühlen lassen",
        .powerBudgetTitle: "Energieprofil",
        .lowPowerBadge: "Stromsparmodus",
        .fullSpeedBadge: "Volle Leistung",
        .lowPowerStatusBody: "Reduzierte Batch-Parallelität zum Batteriesparen",
        .fullSpeedStatusBody: "Hardware-POPCNT-dHash läuft mit voller Effizienz",
        .cleanupHistorySheetTitle: "Verlauf & Wiederherstellung",
        .cleanupLedgerEyebrow: "LOKALES BEREINIGUNGSPROTOKOLL",
        .cleanupBatchesBadge: "{0} Vorgänge",
        .cleanupLedgerHeroBody: "durch lokale Bereinigungen freigegeben · Fotos bleiben 30 Tage in „Zuletzt gelöscht“, Downloads sind per 1 Tipp aus der Quarantäne wiederherstellbar.",
        .exportPlainTextLogButton: "Bereinigungsprotokoll exportieren (.txt)",
        .noCleanupsRecordedTitle: "Noch keine Bereinigungen protokolliert",
        .noCleanupsRecordedBody: "Jede Foto-Bereinigung, HEVC-Komprimierung oder Download-Aufräumaktion wird hier lokal mit Wiederherstellungsstatus gespeichert.",
        .exportTxtButton: ".txt exportieren",
        .restoreFilesButton: "Dateien wiederherstellen",
        .cleanupKindPhotoDeclutter: "Foto-Bereinigung",
        .cleanupKindSwipeDeclutter: "Swipe-Aufräumen",
        .cleanupKindVideoCompression: "HEVC-Videokomprimierung",
        .cleanupKindPhotoSqueeze: "Foto- & Bildkomprimierung",
        .cleanupKindLiveToStill: "Live Photo → Standbild",
        .cleanupKindFilesCleanup: "Dateien- & Downloads-Bereinigung",
        .recoveryBadgeRecentlyDeletedDaysLeft: "In iOS Fotos wiederherstellbar (noch {0} T.)",
        .recoveryBadgeRecentlyDeletedExpired: "30-Tage-Frist in iOS Fotos abgelaufen",
        .recoveryBadgeQuarantinedCount: "1-Tipp-Wiederherstellung ({0} in Quarantäne)",
        .recoveryBadgeRestored: "Am Ursprungsort wiederhergestellt",
        .recoveryBadgeOptimizedCopySaved: "Optimierte Kopie gespeichert · Original 30 T. in Zuletzt gelöscht",
        .recoveryBadgeDemoSimulated: "Demo-Simulation · Im Live-Modus 30 T. wiederherstellbar",
        .logAuditHeaderTitle: "ClearMyiPhone Lokales Bereinigungsprotokoll",
        .logAuditGeneratedLine: "Erstellt: {0}",
        .logAuditLifetimeReclaimedLine: "Insgesamt netto freigegeben: {0}",
        .logAuditTotalBatchesLine: "Vorgänge gesamt: {0}",
        .logAuditNoEntriesLine: "Noch keine Bereinigungsaktionen aufgezeichnet.",
        .logAuditItemsAndReclaimedLine: "  Elemente: {0} · Freigegeben: {1}",
        .logAuditRecoveryLine: "  Wiederherstellung: {0}",
        .protectedVaultSheetTitle: "Geschützter Tresor & Modus",
        .syntheticDemoLibraryTitle: "Synthetische Demo-Mediathek",
        .syntheticDemoLibraryBody: "Teste Beispielbefunde eines iPhone 16 Pro sicher mit prozeduralen Vorschaubildern und simulierten Bereinigungen.",
        .zeroNetworkTitle: "Kein Netzwerk · 100 % auf dem Gerät",
        .zeroNetworkBody: "ClearMyiPhone enthält keinerlei Analyse-SDKs, keine Netzwerkanfragen und keine Cloud-Uploads. Perzeptueller dHash und Laplace-Schärfe laufen ausschließlich lokal im Arbeitsspeicher.",
        .protectedExclusionsHeader: "Geschützte Ausnahmen",
        .protectedExclusionsEmptyBody: "Tippe auf das grüne Schild-Symbol bei Fotos, Serienbildern oder Downloads, um Ausweise, Belege oder Erinnerungsstücke dauerhaft von Scans auszuschließen.",

        .shortcutCheckStorageTitle: "iPhone-Speicherzustand prüfen",
        .shortcutCheckStorageDesc: "Liest freien iPhone-Speicher, löschbaren APFS-Systemcache und den Systemdaten-Zustand 100 % lokal aus.",
        .shortcutCheckStorageShortTitle: "Speicherzustand",
        .shortcutOpenSwipeTitle: "Swipe-Aufräumen öffnen",
        .shortcutOpenSwipeDesc: "Öffnet ClearMyiPhone direkt im schnellen Links/Rechts-Fotokartendeck.",
        .shortcutOpenSwipeShortTitle: "Swipe-Aufräumen",
        .shortcutFindVideosTitle: "Große Videos zum Komprimieren finden",
        .shortcutFindVideosDesc: "Öffnet ClearMyiPhone direkt im Hardware-HEVC-Videokompressor & Live-Photo-Optimierer.",
        .shortcutFindVideosShortTitle: "Videos komprimieren",
        .shortcutStorageHealthSummary: "{0} verfügbar ({1} % belegt, {2} genutzt, {3} löschbarer APFS-Cache). {4}.",

        .toastDemoLoaded: "Demo-Mediathek geladen — Löschen & Zusammenführen werden sicher simuliert",
        .toastEnableNotificationsInSettings: "Mitteilungen in den iOS-Einstellungen erlauben, um Erinnerungen zu planen",
        .toastReminderScheduled: "Lokale Scan-Erinnerung ({0}) aktiviert",
        .toastReminderOff: "Geplante Scan-Erinnerungen deaktiviert",
        .toastLowStorageAlertSet: "Speicherwarnung auf {0} gesetzt",
        .toastLowStorageAlertOff: "Speicherwarnung deaktiviert",
        .toastSimulatedRestoreQuarantined: "Wiederherstellung von {0} Quarantäne-Dateien simuliert",
        .toastRestoredQuarantined: "{0} Dateien in ihre Ursprungsordner wiederhergestellt",
        .toastSimulatedSwipeTrash: "Verschieben von {0} Elementen ({1}) nach „Zuletzt gelöscht“ simuliert",
        .toastMovedSwipeTrash: "{0} Elemente nach iOS „Zuletzt gelöscht“ verschoben (30 Tage Wiederherstellung)",
        .toastTrashCancelled: "Verschieben abgebrochen",
        .progressHevcEncoding: "Hardware-HEVC-Kodierung von „{0}“…",
        .toastSimulatedHevcSaved: "HEVC-Komprimierung simuliert: {0} gespart ({1} %)",
        .toastHevcSaved: "{0} ({1} %) per HEVC eingespart",
        .progressExtractingStills: "Extrahiere Standbilder aus {0} Live Photos…",
        .toastSimulatedLiveToStill: "Umwandlung von {0} Live Photos → Standbilder simuliert ({1} gespart)",
        .toastExtractedStills: "{0} scharfe Standbilder extrahiert · {1} gespart",
        .progressSqueezingPhotos: "ImageIO verkleinert {0} große Fotos…",
        .toastSimulatedPhotoSqueeze: "ImageIO-Verkleinerung simuliert: {0} bei {1} Fotos gespart",
        .toastPhotoSqueezed: "{0} Fotos verkleinert · {1} gespart",
        .toastPhotosAlreadyCompact: "Fotos sind bereits optimal komprimiert",
        .toastSimulatedFileSqueeze: "Verkleinerung von {0} simuliert: {1} gespart ({2} %)",
        .toastFileSqueezed: "{0} verkleinert: {1} gespart ({2} %)",
        .toastDemoCalendarScanned: "Kalender lokal geprüft — {0} Spam-Warnungen erkannt",
        .toastGrantCalendarAccess: "Kalenderzugriff in Einstellungen erlauben, um Spam zu erkennen",
        .toastCalendarScanComplete: "Kalender-Scan abgeschlossen · {0} Spam-Funde",
        .toastSimulatedPurgeSpam: "Löschen von {0} Spam-Terminserien simuliert",
        .toastPurgedSpamEvents: "{0} Spam-Kalendertermine entfernt",
        .toastPurgeSpamFailed: "Spam-Termine konnten nicht entfernt werden: {0}",
        .toastContactsScanDemo: "{0} Duplikatgruppen & {1} unvollständige Einträge gefunden",
        .toastGrantContactsAccess: "Kontaktezugriff in Einstellungen erlauben, um Duplikate zu finden",
        .toastDemoMergedContacts: "{0} gesichert & Zusammenführen von {1} Gruppen simuliert",
        .toastMergedContacts: "Backup erstellt ({0} Kontakte) & {1} Gruppen zusammengeführt",
        .toastDemoRemovedIncompleteContacts: ".vcf gesichert & Entfernen von {0} unvollständigen Kontakten simuliert",
        .toastRemovedIncompleteContacts: ".vcf gesichert & {0} unvollständige Kontakte entfernt",
        .toastDemoRestoredContacts: "Wiederherstellung von {0} Kontakten aus {1} simuliert",
        .toastRestoredContacts: "{0} Kontakte aus .vcf-Sicherung wiederhergestellt",
        .toastRestoreContactsFailed: "Wiederherstellung fehlgeschlagen: {0}",
        .toastStrippedPhotoMetadata: "GPS-, EXIF- & MakerApple-Metadaten lokal entfernt",
        .toastCouldNotScrubPDF: "PDF-Metadaten konnten nicht bereinigt werden",
        .toastStrippedPDFMetadata: "Autor-, Ersteller- & PDF-Metadaten entfernt",
        .toastClipboardEmpty: "Zwischenablage ist leer — zuerst einen Link kopieren",
        .toastStrippedTrackingTags: "{0} Tracking-Parameter aus Link entfernt",
        .toastLinkAlreadyClean: "Link ist bereits sauber — keine Tracking-Parameter gefunden",
        .toastClipboardWiped: "Zwischenablage geleert",
        .toastProtectedInVault: "„{0}“ im Tresor geschützt",
        .toastSimulatedMediaDeleted: "Verschieben von {0} Elementen ({1}) nach „Zuletzt gelöscht“ simuliert",
        .toastMovedMediaToRecentlyDeleted: "{0} Elemente nach iOS „Zuletzt gelöscht“ verschoben (30 Tage Wiederherstellung)",
        .toastCleanupCancelled: "Bereinigung abgebrochen",
        .toastSimulatedFilesQuarantined: "Quarantäne für {0} Dateien ({1}) simuliert",
        .toastFilesQuarantined: "{0} Dateien ({1}) in Quarantäne · per 1 Tipp wiederherstellbar",
        .errorImageUnreadable: "Bilddaten konnten für ImageIO nicht dekodiert werden.",
        .errorImageDestinationFailed: "ImageIO-HEIC/JPEG-Encoder konnte nicht initialisiert werden.",
        .errorImageEncodeFailed: "Komprimiertes HEIC/JPEG-Bild konnte nicht kodiert werden.",
        .errorImageAlreadyOptimal: "Bild ist bereits optimal komprimiert — Original bleibt unverändert.",
        .errorContactsEmptyVCard: "Kontakte werden ohne gültige .vcf-Sicherung nicht geändert.",
        .errorContactsInvalidVCard: "Sicherungsdatei enthält keinen gültigen BEGIN:VCARD-Header.",
        .errorScrubImageUnreadable: "Bildpixel konnten zum Entfernen der Metadaten nicht gelesen werden.",
        .errorScrubDestinationFailed: "Bereinigter Bild-Encoder konnte nicht gestartet werden.",
        .errorScrubFinalizeFailed: "Bereinigtes Bild konnte nicht geschrieben werden.",
        .errorScrubPDFUnreadable: "PDF-Dokument konnte zur Metadaten-Bereinigung nicht geöffnet werden.",
        .errorMediaAssetNotFound: "Element konnte in der Fotomediathek nicht gefunden werden.",
        .errorMediaAVAssetUnavailable: "Lokaler Videostream ist offline nicht verfügbar.",
        .errorMediaExportSessionUnavailable: "Hardware-HEVC-Encoder konnte für diesen Clip nicht gestartet werden.",
        .errorMediaExportFailed: "Videokomprimierung fehlgeschlagen: {0}",
        .errorMediaStillResourceMissing: "Vollauflösendes Standbild im Live Photo nicht gefunden.",
        .recoveryBadgePermanentlyRemoved: "Endgültig gelöscht",
        .errorMediaNoSavings: "Dieses Video ist bereits kompakt, das Original wurde nicht verändert.",
        .scanStageAnalyzedNewest: "Die neuesten {0} von {1} Elementen lokal analysiert · Nichts hochgeladen",
        .toastFilesQuarantineFailed: "Diese Dateien konnten nicht verschoben werden. Es wurde nichts geändert.",
        .toastRestoreFailed: "Diese Dateien konnten nicht wiederhergestellt werden. Öffne ihren Ordner im Tab „Dateien“ erneut und versuche es noch einmal.",
        .toastOriginalsKept: "Kleinere Kopien gesichert. Die Originale bleiben erhalten, daher wurde noch kein Speicher frei.",
        .confirmPurgeSpamTitle: "{0} Kalendertermine löschen?",
        .confirmPurgeSpamBody: "Auch alle künftigen Wiederholungen werden gelöscht. Kalendertermine lassen sich in dieser App nicht wiederherstellen.",
        .confirmMergeContactsTitle: "{0} Kontaktgruppen zusammenführen?",
        .confirmMergeContactsBody: "Zuerst wird eine .vcf-Sicherung angelegt. Apps können Kontaktnotizen nicht lesen, daher gehen die Notizen der zusammengeführten Duplikate verloren.",
        .confirmRemoveShellsTitle: "{0} leere Kontakte entfernen?",
        .confirmRemoveShellsBody: "Diese Einträge haben weder Telefonnummer noch E-Mail, Adresse oder Foto. Zuerst wird eine .vcf-Sicherung angelegt.",
        .confirmRestoreContactsTitle: "Fehlende Kontakte wiederherstellen?",
        .confirmRestoreContactsBody: "Fügt die Kontakte aus dieser Sicherung hinzu, die nicht mehr im Adressbuch sind. Vorhandene Kontakte bleiben unverändert.",
        .emptyQuarantineButton: "Quarantäne leeren ({0})",
        .confirmEmptyQuarantineTitle: "Dateien in der Quarantäne endgültig löschen?",
        .confirmEmptyQuarantineBody: "Dadurch werden {0} frei. Die Dateien lassen sich danach nicht wiederherstellen.",
        .toastQuarantineEmptied: "{0} aus der Quarantäne freigegeben"
    ]

    // MARK: - 4. French (fr)

    private nonisolated static let frenchTable: [L10nKey: String] = [
        .appBrandName: "ClearMyiPhone",
        .recBadge: "REC",
        .uhd4KBadge: "4K",
        .liveBadge: "Live",
        .webCalBadge: "WebCal",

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

        .percentValue: "{0} %",
        .approxValue: "~{0}",
        .positiveValue: "+{0}",
        .negativeValue: "-{0}",
        .negativePercentParen: "(-{0} %)",
        .buttonWithCount: "{0} ({1})",
        .countWithLabel: "{0} {1}",
        .pairSeparatedByDot: "{0} · {1}",
        .bulletItemLine: "• {0}",
        .beforeToAfterLine: "{0} → {1}",
        .beforeToApproxAfterPercentLine: "{0} → ~{1} (-{2} %)",
        .resolutionBeforeToApproxAfterPercentLine: "{0} · {1} → ~{2} (-{3} %)",
        .whySafeLine: "Pourquoi c’est sûr : {0}",
        .reclaimAmountLine: "Libérer {0}",
        .selectedCountSummary: "{0} sélectionnés",
        .cardsCountBadge: "{0} cartes",
        .categoryItemsSelectedSummary: "{0} éléments · {1} sélectionnés",
        .systemDefaultWithLanguage: "Langue du système ({0})",
        .usedPercentFullBadge: "{0} % utilisé",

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
        .scanStageIdleComplete: "Analyse 100 % locale terminée · Aucun envoi cloud",
        .scanStageDemoSummary: "{0} éléments détectés · {1} groupes de rafales · 100 % sur l’appareil",
        .scanStageComputingDHash: "Calcul des empreintes perceptuelles dHash 64 bits…",
        .scanStageEvaluatingSharpness: "Évaluation de la netteté laplacienne et des débits 4K…",
        .scanStageRankingBestShots: "Classement des meilleurs clichés et filtrage du Coffre…",
        .scanStageNeedPermission: "Autorisez l’accès à Photos ou essayez la bibliothèque démo",
        .scanStagePreparingPhotoKit: "Préparation de l’analyse locale PhotoKit…",
        .scanStageAnalyzingProgress: "Analyse locale de {0} sur {1} éléments…",
        .scanStageAnalyzedTotal: "{0} éléments analysés localement · Aucun envoi",

        .fallbackPhotoTitle: "Photo iPhone",
        .fallbackScreenshotTitle: "Capture d’écran iPhone",
        .fallbackVideoTitle: "Vidéo iPhone",
        .fallbackLivePhotoTitle: "Live Photo",
        .subtitleScreenRecording: "Enregistrement d’écran · {0}",
        .subtitlePNGScreenshot: "Capture PNG · {0}",
        .subtitleVideoResolution: "{0} · Vidéo",
        .subtitleSoftFocus: "Netteté {0} / 100 · Mise au point douce",
        .subtitleLivePhotoResolution: "Live Photo · {0}",
        .subtitlePhotoResolutionSharpness: "{0} · Netteté {1}",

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
        .swipeFilterRecent: "Récents",
        .swipeFilterScreenshots: "Captures",
        .swipeStagedAndKeptSummary: "{0} en file · {1} gardées",
        .swipeRemainingInDeckSummary: "{0} restantes dans la pile",
        .swipeStampKeep: "GARDER",
        .swipeStampStageTrash: "CORBEILLE",
        .keepProtectedInVaultAccessibility: "Protéger dans le Coffre",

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
        .burstGroupsCountSummary: "{0} groupes de rafales · Le meilleur cliché reste intact",
        .dHashThresholdBadge: "dHash ≤ 10 bits",
        .sharpnessScoreBadge: "Netteté {0}",
        .clusterWindowSeconds: "{0} clichés en rafale · intervalle de {1} s",
        .clusterWindowMinutes: "{0} clichés similaires · intervalle de {1} min",
        .clusterWindowDuplicates: "{0} copies en double",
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
        .removeSelectedFilesDemoMessage: "Mode démo — simule la mise en quarantaine de {0} fichiers ({1}).",
        .removeSelectedFilesLiveMessage: "{0} fichiers ({1}) seront placés en quarantaine locale pour restauration en 1 geste.",
        .sha256DuplicateOfLine: "SHA-256 = {0}",
        .demoFolderDownloadsLabel: "Sur mon iPhone / Téléchargements",
        .demoFolderDocumentsLabel: "Sur mon iPhone / Documents",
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
        .calendarScanPromptBody: "Analysez EventKit localement pour détecter les abonnements .ics suspects, fausses alertes de sécurité et domaines d’hameçonnage.",
        .calendarZeroThreatsBody: "Aucun abonnement calendrier suspect ni alerte d’hameçonnage détecté.",
        .subscribedCalendarDeleteGuide: "Réglages → Apps → Calendrier → Comptes Calendrier → Calendriers abonnés (« {0} ») → Supprimer le compte.",
        .calendarReasonScarewareBadge: "Texte alarmiste / hameçonnage",
        .calendarReasonSuspiciousDomainBadge: "Domaine de lien suspect",
        .calendarReasonRogueSubscribedBadge: "Calendrier abonné suspect",
        .calendarReasonDailySpamBadge: "Spam quotidien récurrent",
        .calendarMatchedKeywordIndicator: "Mot-clé détecté : « {0} »",
        .calendarPhishingTLDIndicator: "Domaine suspect ({0})",
        .calendarSubscribedIndicator: "Abonné : {0}",
        .calendarDailyAlertIndicator: "Alerte quotidienne haute fréquence",
        .safariHygieneHeader: "Hygiène notifications Web et données Safari",
        .safariHygieneBody: "Bloquez les notifications Web abusives et libérez des gigaoctets de cache Safari.",
        .safariGuideStep1: "1. Réglages → Notifications → faites défiler jusqu’aux sites Web / Safari → désactivez les domaines inconnus.",
        .safariGuideStep2: "2. Réglages → Apps → Safari → Effacer historique, données de site (ou Avancé → Données de sites pour trier sélectivement).",
        .safariGuideStep3: "3. Réglages → Apps → Safari → Bloquer les pop-up et Alerte de site frauduleux → vérifiez que les deux sont activés.",
        .contactsMergerHeader: "Fusion intelligente des contacts",
        .contactsSafetyPledge: "Sécurité obligatoire : sauvegarde .vcf horodatée avant toute fusion ou suppression.",
        .backupAndMergeButton: "Sauvegarder et fusionner",
        .cleanEmptyShellsButton: "Nettoyer les fiches vides",
        .latestVcfSnapshotLabel: "Dernière sauvegarde .vcf de secours",
        .contactUnnamedPlaceholder: "(Contact sans nom)",
        .contactMergedPlaceholder: "Contact fusionné",
        .contactMatchSharedPhone: "Même numéro de téléphone",
        .contactMatchSharedEmail: "Même adresse e-mail",
        .contactMatchIdenticalName: "Nom complet identique",
        .contactMatchDuplicateFields: "Champs de contact en double",
        .contactIncompleteMissingName: "Nom manquant",
        .contactIncompleteMissingReachability: "Sans téléphone ni e-mail",
        .contactClusterHeaderLine: "{0} · {1}",
        .contactClusterDetailLine: "{0} · {1} tél. / {2} e-mail",
        .vcfBackupSummaryLine: "{0} contacts · {1}",
        .exifScrubberHeader: "Nettoyeur EXIF / GPS et liens",
        .scrubPhotoExifButton: "Nettoyer EXIF photo",
        .scrubPdfButton: "Nettoyer PDF",
        .shareCleanButton: "Partager propre",
        .privacyTagExactGPS: "Coordonnées GPS exactes",
        .privacyTagExactGPSWithSample: "Coordonnées GPS exactes ({0})",
        .privacyTagExifSummary: "Objectif, n° de série et horodatage ({0} balises EXIF)",
        .privacyTagDeviceSummary: "Modèle d’iPhone et notes MakerApple ({0} balises)",
        .clipboardSanitizerHeader: "Nettoyeur de liens suivis (presse-papiers)",
        .cleanCopiedLinkButton: "Nettoyer le lien copié",
        .wipeClipboardButton: "Vider le presse-papiers",
        .removedTrackingParamsLine: "− {0}",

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
        .trendCat4KVideos: "Vidéos 4K",
        .trendCatScreenshots: "Captures d’écran",
        .trendCatSimilarBursts: "Similaires et rafales",
        .trendCatLivePhotos: "Live Photos",
        .trendCatBlurryShots: "Photos floues",
        .trendCatDownloadsFiles: "Téléchargements et fichiers",
        .trendNoChange: "Aucun changement",
        .unmaskingSystemDataHeader: "Comprendre les « Données système » iOS",
        .severityHealthyBadge: "Empreinte normale",
        .severityStagingBadge: "Cache temporaire élevé",
        .severityRunawayBadge: "Gonflement Données système détecté",
        .openIOSSettingsButton: "Ouvrir Réglages iOS",
        .scopeCleanableInApp: "Nettoyable dans l’app",
        .scopeRequiresIOSSettings: "Via Réglages iOS",
        .showAllSystemDataBuckets: "Afficher les 6 catégories Données système",
        .showFewerBuckets: "Afficher moins de catégories",
        .sysFootprintRangeGB: "{0}–{1} Go",
        .sysCompSafariTitle: "Données de sites et caches hors ligne Safari",
        .sysCompSafariExplanation: "Bases IndexedDB, caches de service workers et tampons multimédias stockés par les sites consultés.",
        .sysCompSafariAction: "Réglages → Apps → Safari → Effacer historique, données de site",
        .sysCompMessagesTitle: "Pièces jointes indexées Messages et Mail",
        .sysCompMessagesExplanation: "Vidéos, photos et index Spotlight conservés dans les longues conversations et boîtes mail.",
        .sysCompMessagesAction: "Réglages → Général → Stockage de l’iPhone → Messages → Vérifier les pièces jointes",
        .sysCompOtaTitle: "Mises à jour logicielles iOS téléchargées en attente",
        .sysCompOtaExplanation: "Paquets de mise à jour iOS téléchargés automatiquement en attente d’installation ou de suppression.",
        .sysCompOtaAction: "Réglages → Général → Stockage de l’iPhone → Mise à jour iOS → Supprimer la mise à jour",
        .sysCompFilesTitle: "Sur mon iPhone et fichiers de synchronisation",
        .sysCompFilesExplanation: "Archives oubliées dans Téléchargements, exports en double et fichiers temporaires locaux.",
        .sysCompFilesAction: "Nettoyez directement dans ClearMyiPhone → onglet Fichiers (restauration en 1 geste)",
        .sysCompVoicesTitle: "Voix, traduction et modèles ML sur l’appareil",
        .sysCompVoicesExplanation: "Voix neuronales téléchargées, langues hors ligne et modèles de dictée clavier.",
        .sysCompVoicesAction: "Réglages → Général → Stockage de l’iPhone → Voix du système",
        .sysCompApfsTitle: "Caches système purgeables APFS et journaux",
        .sysCompApfsExplanation: "Tampons de streaming, aperçus cloud et journaux marqués purgeables par APFS cache_delete.",
        .sysCompApfsAction: "Purgés automatiquement par iOS en cas de manque d’espace ou après un redémarrage complet",
        .sysStep1RemoveOtaAndTrash: "1. Supprimer les mises à jour OTA et vider les corbeilles : ouvrez Réglages → Général → Stockage de l’iPhone pour supprimer toute mise à jour en attente, puis videz Photos → Supprimés récemment et Fichiers → Supprimés récemment.",
        .sysStep2PurgeSafariCaches: "2. Vider le cache Safari : ouvrez Réglages → Apps → Safari → Effacer historique, données de site pour libérer plusieurs gigaoctets.",
        .sysStep3RestartForCacheDelete: "3. Déclencher le nettoyage APFS cache_delete : éteignez complètement l’iPhone, patientez 30 secondes puis rallumez-le afin de purger les caches système orphelins.",
        .sysDiagRunawayHeadline: "Gonflement anormal des Données système iOS ({0})",
        .sysDiagRunawaySummary: "L’empreinte de vos caches système correspond au bogue connu d’inflation des Données système sous iOS 17–26 (35–60 Go+ de caches APFS non purgés, paquets OTA ou corbeilles non vidées).",
        .sysDiagStagingHeadline: "{0} dans les caches APFS purgeables non vidés",
        .sysDiagStagingSummary: "iOS conserve un volume important de caches purgeables, de fichiers OTA en attente ou d’éléments Supprimés récemment non évincés.",
        .sysDiagHealthyHeadline: "Données système et caches APFS sains",
        .sysDiagHealthySummary: "Le cache purgeable ({0}) se situe dans les limites normales d’iOS. Aucun gonflement anormal détecté.",
        .cleanupHistoryCardTitle: "Historique, récupération et journal (.txt)",
        .cleanupHistorySummaryLine: "{0} lots · {1} libérés",
        .schedulesHeader: "Rappels d’analyse, alertes d’espace et Raccourcis",
        .scheduledReminderTitle: "Rappel d’analyse programmé (aucune suppression automatique)",
        .cadenceOffTitle: "Non",
        .cadenceWeeklyTitle: "Hebdo",
        .cadenceMonthlyTitle: "Mensuel",
        .cadenceOffDesc: "Analyses manuelles uniquement — aucune notification en arrière-plan",
        .cadenceWeeklyDesc: "Dimanche à 10 h 00 · Simple rappel, aucune suppression automatique",
        .cadenceMonthlyDesc: "Le 1er du mois à 10 h 00 · Simple rappel, aucune suppression automatique",
        .lowStorageAlertTitle: "Seuil d’alerte d’espace faible",
        .thresholdGBLabel: "{0} Go",
        .lowStorageAlertNotificationTitle: "Stockage iPhone faible ({0} libres)",
        .lowStorageAlertBodyWithReclaim: "Seulement {0} libres (sous votre alerte de {1}). Vérifiez ~{2} libérables localement — rien n’est supprimé sans votre accord.",
        .lowStorageAlertBodyScanPrompt: "Seulement {0} libres (sous votre alerte de {1}). Lancez une analyse locale pour vérifier vos photos, vidéos 4K et Téléchargements.",
        .scheduledNotificationTitle: "Bilan de stockage ClearMyiPhone",
        .scheduledNotificationBody: "Vérifiez vos nouvelles rafales, vidéos 4K et Téléchargements localement sur votre iPhone. Rien n’est supprimé sans confirmation.",
        .shortcutsReadyTitle: "Compatible Raccourcis Apple et Bouton Action",
        .shortcutsReadyBody: "Actions Raccourcis intégrées : « Vérifier l’état du stockage », « Ouvrir le tri par glissement » et « Trouver les vidéos volumineuses à compresser ».",
        .thermalStateTitle: "État thermique",
        .thermalNominalTitle: "Nominal",
        .thermalFairTitle: "Tiède",
        .thermalSeriousTitle: "Élevé",
        .thermalCriticalTitle: "Critique",
        .thermalNominalDesc: "Frais et optimal pour l’analyse locale des photos",
        .thermalFairDesc: "Légèrement tiède — activité normale",
        .thermalSeriousDesc: "Charge thermique élevée — mettez l’encodage 4K en pause",
        .thermalCriticalDesc: "Limitation thermique active — laissez refroidir l’iPhone",
        .powerBudgetTitle: "Gestion d’énergie",
        .lowPowerBadge: "Économie",
        .fullSpeedBadge: "Pleine vitesse",
        .lowPowerStatusBody: "Parallélisme réduit pour économiser la batterie",
        .fullSpeedStatusBody: "dHash matériel POPCNT à pleine efficacité",
        .cleanupHistorySheetTitle: "Historique et récupération",
        .cleanupLedgerEyebrow: "JOURNAL DE NETTOYAGE LOCAL",
        .cleanupBatchesBadge: "{0} lots",
        .cleanupLedgerHeroBody: "libérés via les nettoyages locaux · Les photos restent 30 jours dans Supprimés récemment et les téléchargements sont restaurables en 1 geste.",
        .exportPlainTextLogButton: "Exporter le journal de nettoyage (.txt)",
        .noCleanupsRecordedTitle: "Aucun nettoyage enregistré",
        .noCleanupsRecordedBody: "Chaque lot de photos, compression HEVC ou nettoyage de Téléchargements est consigné ici localement avec son statut de récupération.",
        .exportTxtButton: "Exporter .txt",
        .restoreFilesButton: "Restaurer les fichiers",
        .cleanupKindPhotoDeclutter: "Nettoyage de photos",
        .cleanupKindSwipeDeclutter: "Tri par glissement",
        .cleanupKindVideoCompression: "Compression vidéo HEVC",
        .cleanupKindPhotoSqueeze: "Compression photos et images",
        .cleanupKindLiveToStill: "Live Photo → Fixe",
        .cleanupKindFilesCleanup: "Nettoyage fichiers et téléchargements",
        .recoveryBadgeRecentlyDeletedDaysLeft: "Récupérable dans Photos iOS ({0} j restants)",
        .recoveryBadgeRecentlyDeletedExpired: "Délai de 30 jours dans Photos expiré",
        .recoveryBadgeQuarantinedCount: "Restaurable en 1 geste ({0} en quarantaine)",
        .recoveryBadgeRestored: "Restauré à l’emplacement d’origine",
        .recoveryBadgeOptimizedCopySaved: "Copie optimisée enregistrée · Original dans Supprimés récemment (30 j)",
        .recoveryBadgeDemoSimulated: "Simulation démo · Récupérable en mode réel (30 j)",
        .logAuditHeaderTitle: "Journal local d’audit de nettoyage ClearMyiPhone",
        .logAuditGeneratedLine: "Généré le : {0}",
        .logAuditLifetimeReclaimedLine: "Total net libéré : {0}",
        .logAuditTotalBatchesLine: "Nombre total de lots : {0}",
        .logAuditNoEntriesLine: "Aucune action de nettoyage enregistrée pour le moment.",
        .logAuditItemsAndReclaimedLine: "  Éléments : {0} · Libéré : {1}",
        .logAuditRecoveryLine: "  Récupération : {0}",
        .protectedVaultSheetTitle: "Coffre protégé et mode",
        .syntheticDemoLibraryTitle: "Bibliothèque démo synthétique",
        .syntheticDemoLibraryBody: "Prévisualisez en toute sécurité des résultats d’iPhone 16 Pro avec vignettes procédurales et nettoyages simulés.",
        .zeroNetworkTitle: "Zéro réseau · 100 % sur l’appareil",
        .zeroNetworkBody: "ClearMyiPhone ne contient aucun SDK d’analyse, aucune requête réseau et aucun envoi cloud. Les calculs dHash perceptuel et de netteté laplacienne s’exécutent strictement en mémoire locale.",
        .protectedExclusionsHeader: "Exclusions protégées",
        .protectedExclusionsEmptyBody: "Touchez le bouclier vert sur une photo, rafale ou fichier téléchargé pour exclure définitivement vos pièces d’identité, reçus ou souvenirs des prochaines analyses.",

        .shortcutCheckStorageTitle: "Vérifier l’état du stockage de l’iPhone",
        .shortcutCheckStorageDesc: "Lit la capacité libre de l’iPhone, le cache APFS purgeable et l’état des Données système 100 % localement.",
        .shortcutCheckStorageShortTitle: "État du stockage",
        .shortcutOpenSwipeTitle: "Ouvrir le tri par glissement",
        .shortcutOpenSwipeDesc: "Ouvre ClearMyiPhone directement dans la pile rapide de tri photo gauche/droite.",
        .shortcutOpenSwipeShortTitle: "Tri par glissement",
        .shortcutFindVideosTitle: "Trouver les vidéos volumineuses à compresser",
        .shortcutFindVideosDesc: "Ouvre ClearMyiPhone directement dans le compresseur vidéo matériel HEVC et l’optimiseur Live Photos.",
        .shortcutFindVideosShortTitle: "Compresser les vidéos",
        .shortcutStorageHealthSummary: "{0} disponibles ({1} % utilisé, {2} utilisés, {3} cache APFS purgeable). {4}.",

        .toastDemoLoaded: "Bibliothèque démo chargée — suppressions et fusions simulées sans risque",
        .toastEnableNotificationsInSettings: "Activez les notifications dans Réglages iOS pour programmer des rappels",
        .toastReminderScheduled: "Rappel d’analyse locale ({0}) programmé",
        .toastReminderOff: "Rappels d’analyse désactivés",
        .toastLowStorageAlertSet: "Alerte d’espace faible réglée sur {0}",
        .toastLowStorageAlertOff: "Alerte d’espace faible désactivée",
        .toastSimulatedRestoreQuarantined: "Restauration simulée de {0} fichiers en quarantaine",
        .toastRestoredQuarantined: "{0} fichiers restaurés dans leurs dossiers d’origine",
        .toastSimulatedSwipeTrash: "Envoi simulé de {0} éléments ({1}) vers Supprimés récemment",
        .toastMovedSwipeTrash: "{0} éléments déplacés vers Supprimés récemment iOS (récupération 30 j)",
        .toastTrashCancelled: "Mise à la corbeille annulée",
        .progressHevcEncoding: "Encodage matériel HEVC de « {0} »…",
        .toastSimulatedHevcSaved: "Compression HEVC simulée : {0} gagnés ({1} %)",
        .toastHevcSaved: "{0} ({1} %) économisés via HEVC",
        .progressExtractingStills: "Extraction des images fixes de {0} Live Photos…",
        .toastSimulatedLiveToStill: "Conversion simulée de {0} Live Photos → Fixes ({1} gagnés)",
        .toastExtractedStills: "{0} images fixes extraites · {1} économisés",
        .progressSqueezingPhotos: "Compression ImageIO de {0} photos volumineuses…",
        .toastSimulatedPhotoSqueeze: "Compression ImageIO simulée : {0} gagnés sur {1} photos",
        .toastPhotoSqueezed: "{0} photos réduites · {1} économisés",
        .toastPhotosAlreadyCompact: "Les photos sont déjà compressées de façon optimale",
        .toastSimulatedFileSqueeze: "Compression simulée de {0} : {1} gagnés ({2} %)",
        .toastFileSqueezed: "{0} réduit : {1} économisés ({2} %)",
        .toastDemoCalendarScanned: "Calendriers analysés localement — {0} menaces spam détectées",
        .toastGrantCalendarAccess: "Autorisez l’accès au Calendrier dans Réglages pour détecter les spams",
        .toastCalendarScanComplete: "Analyse du calendrier terminée · {0} spams détectés",
        .toastSimulatedPurgeSpam: "Suppression simulée de {0} séries de spams",
        .toastPurgedSpamEvents: "{0} événements spam supprimés du calendrier",
        .toastPurgeSpamFailed: "Échec de suppression des spams : {0}",
        .toastContactsScanDemo: "{0} groupes de doublons et {1} fiches incomplètes détectés",
        .toastGrantContactsAccess: "Autorisez l’accès aux Contacts dans Réglages pour détecter les doublons",
        .toastDemoMergedContacts: "{0} enregistré et fusion simulée de {1} groupes",
        .toastMergedContacts: "Sauvegarde créée ({0} contacts) et {1} groupes fusionnés",
        .toastDemoRemovedIncompleteContacts: "Sauvegarde .vcf créée et suppression simulée de {0} fiches incomplètes",
        .toastRemovedIncompleteContacts: "Sauvegarde .vcf créée et {0} fiches incomplètes supprimées",
        .toastDemoRestoredContacts: "Restauration simulée de {0} contacts depuis {1}",
        .toastRestoredContacts: "{0} contacts restaurés depuis la sauvegarde .vcf",
        .toastRestoreContactsFailed: "Échec de la restauration : {0}",
        .toastStrippedPhotoMetadata: "Métadonnées GPS, EXIF et MakerApple supprimées localement",
        .toastCouldNotScrubPDF: "Impossible de nettoyer les métadonnées du PDF",
        .toastStrippedPDFMetadata: "Métadonnées d’auteur et de création retirées du PDF",
        .toastClipboardEmpty: "Le presse-papiers est vide — copiez d’abord un lien",
        .toastStrippedTrackingTags: "{0} paramètres de suivi retirés du lien copié",
        .toastLinkAlreadyClean: "Lien déjà propre — aucun paramètre de suivi détecté",
        .toastClipboardWiped: "Presse-papiers vidé",
        .toastProtectedInVault: "« {0} » protégé dans le Coffre",
        .toastSimulatedMediaDeleted: "Envoi simulé de {0} éléments ({1}) vers Supprimés récemment",
        .toastMovedMediaToRecentlyDeleted: "{0} éléments déplacés vers Supprimés récemment iOS (récupération 30 j)",
        .toastCleanupCancelled: "Nettoyage annulé",
        .toastSimulatedFilesQuarantined: "Mise en quarantaine simulée de {0} fichiers ({1})",
        .toastFilesQuarantined: "{0} fichiers ({1}) en quarantaine · restaurables en 1 geste",
        .errorImageUnreadable: "Impossible de décoder les données de l’image pour ImageIO.",
        .errorImageDestinationFailed: "Impossible d’initialiser l’encodeur HEIC/JPEG ImageIO.",
        .errorImageEncodeFailed: "Échec de l’encodage de l’image compressée HEIC/JPEG.",
        .errorImageAlreadyOptimal: "L’image est déjà parfaitement compressée — original conservé.",
        .errorContactsEmptyVCard: "Modification refusée sans sauvegarde .vcf valide.",
        .errorContactsInvalidVCard: "La sauvegarde ne contient pas d’en-tête BEGIN:VCARD valide.",
        .errorScrubImageUnreadable: "Impossible de décoder les pixels pour le nettoyage des métadonnées.",
        .errorScrubDestinationFailed: "Impossible d’initialiser l’encodeur d’image propre.",
        .errorScrubFinalizeFailed: "Échec de l’écriture de l’image sans métadonnées.",
        .errorScrubPDFUnreadable: "Impossible d’ouvrir le document PDF pour nettoyer ses métadonnées.",
        .errorMediaAssetNotFound: "Élément introuvable dans la photothèque.",
        .errorMediaAVAssetUnavailable: "Le flux vidéo local est indisponible hors ligne.",
        .errorMediaExportSessionUnavailable: "Impossible d’initialiser l’encodeur matériel HEVC pour cette vidéo.",
        .errorMediaExportFailed: "Échec de la compression vidéo : {0}",
        .errorMediaStillResourceMissing: "Impossible de localiser l’image fixe pleine résolution dans la Live Photo.",
        .recoveryBadgePermanentlyRemoved: "Supprimé définitivement",
        .errorMediaNoSavings: "Cette vidéo est déjà compacte, l’original n’a pas été modifié.",
        .scanStageAnalyzedNewest: "{0} éléments les plus récents sur {1} analysés localement · Aucun envoi",
        .toastFilesQuarantineFailed: "Impossible de déplacer ces fichiers. Rien n’a été modifié.",
        .toastRestoreFailed: "Impossible de restaurer ces fichiers. Rouvrez leur dossier dans l’onglet Fichiers, puis réessayez.",
        .toastOriginalsKept: "Copies plus légères enregistrées. Les originaux sont conservés, aucun espace n’est donc encore libéré.",
        .confirmPurgeSpamTitle: "Supprimer {0} événements du calendrier ?",
        .confirmPurgeSpamBody: "Toutes les répétitions futures seront aussi supprimées. Cette app ne peut pas restaurer les événements du calendrier.",
        .confirmMergeContactsTitle: "Fusionner {0} groupes de contacts ?",
        .confirmMergeContactsBody: "Une sauvegarde .vcf est d’abord enregistrée. Les apps ne peuvent pas lire les notes des contacts : celles des doublons fusionnés seront perdues.",
        .confirmRemoveShellsTitle: "Supprimer {0} contacts vides ?",
        .confirmRemoveShellsBody: "Ces fiches n’ont ni téléphone, ni e-mail, ni adresse, ni photo. Une sauvegarde .vcf est d’abord enregistrée.",
        .confirmRestoreContactsTitle: "Restaurer les contacts manquants ?",
        .confirmRestoreContactsBody: "Ajoute les contacts de cette sauvegarde qui ne sont plus dans votre carnet. Les contacts existants ne changent pas.",
        .emptyQuarantineButton: "Vider la quarantaine ({0})",
        .confirmEmptyQuarantineTitle: "Supprimer définitivement les fichiers en quarantaine ?",
        .confirmEmptyQuarantineBody: "Cela libère {0}. Les fichiers ne pourront plus être restaurés.",
        .toastQuarantineEmptied: "{0} libérés de la quarantaine"
    ]

    // MARK: - 5. Japanese (ja)

    private nonisolated static let japaneseTable: [L10nKey: String] = [
        .appBrandName: "ClearMyiPhone",
        .recBadge: "REC",
        .uhd4KBadge: "4K",
        .liveBadge: "Live",
        .webCalBadge: "購読",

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

        .percentValue: "{0}%",
        .approxValue: "~{0}",
        .positiveValue: "+{0}",
        .negativeValue: "-{0}",
        .negativePercentParen: "(-{0}%)",
        .buttonWithCount: "{0} ({1})",
        .countWithLabel: "{0} {1}",
        .pairSeparatedByDot: "{0} · {1}",
        .bulletItemLine: "• {0}",
        .beforeToAfterLine: "{0} → {1}",
        .beforeToApproxAfterPercentLine: "{0} → ~{1} (-{2}%)",
        .resolutionBeforeToApproxAfterPercentLine: "{0} · {1} → ~{2} (-{3}%)",
        .whySafeLine: "安全な理由: {0}",
        .reclaimAmountLine: "確保可能: {0}",
        .selectedCountSummary: "{0} 件を選択中",
        .cardsCountBadge: "{0} 枚",
        .categoryItemsSelectedSummary: "{0} 件 · {1} 件選択中",
        .systemDefaultWithLanguage: "システムのデフォルト ({0})",
        .usedPercentFullBadge: "{0}% 使用中",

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
        .scanStageIdleComplete: "100%デバイス内スキャン完了 · クラウド送信ゼロ",
        .scanStageDemoSummary: "{0} 件の検出 · {1} 件の連写グループ · 100%デバイス内処理",
        .scanStageComputingDHash: "64ビット知覚dHashフィンガープリントを計算中…",
        .scanStageEvaluatingSharpness: "ラプラシアン輪郭鮮明度と4Kビットレートを評価中…",
        .scanStageRankingBestShots: "ベストショットを選定し保護庫を除外中…",
        .scanStageNeedPermission: "写真へのアクセスを許可するかデモライブラリをお試しください",
        .scanStagePreparingPhotoKit: "デバイス内のPhotoKitスキャンを準備中…",
        .scanStageAnalyzingProgress: "デバイス内で {1} 件中 {0} 件を解析中…",
        .scanStageAnalyzedTotal: "{0} 件をデバイス内で解析完了 · 外部送信ゼロ",

        .fallbackPhotoTitle: "iPhone写真",
        .fallbackScreenshotTitle: "スクリーンショット",
        .fallbackVideoTitle: "iPhone動画クリップ",
        .fallbackLivePhotoTitle: "Live Photo",
        .subtitleScreenRecording: "画面収録 · {0}",
        .subtitlePNGScreenshot: "PNGスクリーンショット · {0}",
        .subtitleVideoResolution: "{0} · 動画",
        .subtitleSoftFocus: "鮮明度 {0} / 100 · ソフトフォーカス",
        .subtitleLivePhotoResolution: "Live Photo · {0}",
        .subtitlePhotoResolutionSharpness: "{0} · 鮮明度 {1}",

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
        .swipeFilterRecent: "最近",
        .swipeFilterScreenshots: "スクショ",
        .swipeStagedAndKeptSummary: "削除候補 {0} · 保持 {1}",
        .swipeRemainingInDeckSummary: "残り {0} 枚",
        .swipeStampKeep: "残す",
        .swipeStampStageTrash: "削除候補",
        .keepProtectedInVaultAccessibility: "保護庫で保護する",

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
        .burstGroupsCountSummary: "{0} 件の連写グループ · ベストショットは常に保護",
        .dHashThresholdBadge: "dHash ≤ 10ビット",
        .sharpnessScoreBadge: "鮮明度 {0}",
        .clusterWindowSeconds: "{0} 枚の連写 · {1} 秒間",
        .clusterWindowMinutes: "{0} 枚の類似写真 · {1} 分間",
        .clusterWindowDuplicates: "{0} 枚の重複コピー",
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
        .removeSelectedFilesDemoMessage: "デモモード — {0} 件のファイル（{1}）の隔離をシミュレートします。",
        .removeSelectedFilesLiveMessage: "{0} 件のファイル（{1}）をアプリ内の復元隔離庫へ移動します（1タップで復元可能）。",
        .sha256DuplicateOfLine: "SHA-256一致 = {0}",
        .demoFolderDownloadsLabel: "このiPhone内 / ダウンロード",
        .demoFolderDocumentsLabel: "このiPhone内 / 書類",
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
        .calendarScanPromptBody: "EventKitを端末内でスキャンし、不審な.ics購読、偽のセキュリティ警告、フィッシングドメインを検出します。",
        .calendarZeroThreatsBody: "不審なカレンダー購読やフィッシング警告は検出されませんでした。",
        .subscribedCalendarDeleteGuide: "設定 → アプリ → カレンダー → カレンダーアカウント → 照会カレンダー（「{0}」）→ アカウントを削除。",
        .calendarReasonScarewareBadge: "偽警告・フィッシング文面",
        .calendarReasonSuspiciousDomainBadge: "不審なリンクドメイン",
        .calendarReasonRogueSubscribedBadge: "不審な購読カレンダー",
        .calendarReasonDailySpamBadge: "連日繰り返しのスパム通知",
        .calendarMatchedKeywordIndicator: "検出語句:「{0}」",
        .calendarPhishingTLDIndicator: "フィッシングドメイン ({0})",
        .calendarSubscribedIndicator: "購読カレンダー: {0}",
        .calendarDailyAlertIndicator: "高頻度の連日アラート",
        .safariHygieneHeader: "Safari Webプッシュ通知とサイトデータ整理",
        .safariHygieneBody: "不審なWebプッシュ通知を止め、数GBのSafariキャッシュを解放します。",
        .safariGuideStep1: "1. 設定 → 通知 → Webクリップ / Safariサイト一覧へスクロール → 見覚えのないドメインをオフにします。",
        .safariGuideStep2: "2. 設定 → アプリ → Safari → 履歴とWebサイトデータを消去（または「詳細 → Webサイトデータ」で個別に削除）。",
        .safariGuideStep3: "3. 設定 → アプリ → Safari →「ポップアップブロック」と「詐欺Webサイトの警告」が両方オンであることを確認します。",
        .contactsMergerHeader: "スマート連絡先統合",
        .contactsSafetyPledge: "必須安全保護: 統合・削除の前に日時付き.vcfバックアップを自動保存します。",
        .backupAndMergeButton: "バックアップして統合",
        .cleanEmptyShellsButton: "空の連絡先を整理",
        .latestVcfSnapshotLabel: "最新の.vcf復元スナップショット",
        .contactUnnamedPlaceholder: "（名前なし）",
        .contactMergedPlaceholder: "統合された連絡先",
        .contactMatchSharedPhone: "同一の電話番号",
        .contactMatchSharedEmail: "同一のメールアドレス",
        .contactMatchIdenticalName: "同姓同名",
        .contactMatchDuplicateFields: "重複する連絡先項目",
        .contactIncompleteMissingName: "名前なし",
        .contactIncompleteMissingReachability: "電話・メールなし",
        .contactClusterHeaderLine: "{0} · {1}",
        .contactClusterDetailLine: "{0} · 電話 {1} / メール {2}",
        .vcfBackupSummaryLine: "連絡先 {0} 件 · {1}",
        .exifScrubberHeader: "EXIF / GPS削除 ＆ 追跡リンク浄化",
        .scrubPhotoExifButton: "写真のEXIF削除",
        .scrubPdfButton: "PDF情報削除",
        .shareCleanButton: "クリーン共有",
        .privacyTagExactGPS: "正確なGPS位置座標",
        .privacyTagExactGPSWithSample: "正確なGPS位置座標 ({0})",
        .privacyTagExifSummary: "レンズ・シリアル番号・撮影日時（EXIF {0} 項目）",
        .privacyTagDeviceSummary: "iPhone機種名・MakerApple情報（{0} 項目）",
        .clipboardSanitizerHeader: "クリップボード追跡URLクリーナー",
        .cleanCopiedLinkButton: "コピーしたURLを浄化",
        .wipeClipboardButton: "クリップボード消去",
        .removedTrackingParamsLine: "− {0}",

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
        .trendCat4KVideos: "4K動画",
        .trendCatScreenshots: "スクリーンショット",
        .trendCatSimilarBursts: "類似写真と連写",
        .trendCatLivePhotos: "Live Photos",
        .trendCatBlurryShots: "ピンぼけ写真",
        .trendCatDownloadsFiles: "ダウンロードとファイル",
        .trendNoChange: "変化なし",
        .unmaskingSystemDataHeader: "iOS「システムデータ」の正体を解説",
        .severityHealthyBadge: "正常範囲",
        .severityStagingBadge: "一時キャッシュ多め",
        .severityRunawayBadge: "システムデータ肥大化を検出",
        .openIOSSettingsButton: "iOSの「設定」を開く",
        .scopeCleanableInApp: "アプリ内で整理可能",
        .scopeRequiresIOSSettings: "iOS設定が必要",
        .showAllSystemDataBuckets: "システムデータの全6項目を表示",
        .showFewerBuckets: "表示を折りたたむ",
        .sysFootprintRangeGB: "{0}〜{1} GB",
        .sysCompSafariTitle: "SafariのWebサイトデータとオフラインキャッシュ",
        .sysCompSafariExplanation: "訪問したWebサイトが保存したIndexedDB、Service Workerキャッシュ、メディアバッファ。",
        .sysCompSafariAction: "設定 → アプリ → Safari → 履歴とWebサイトデータを消去",
        .sysCompMessagesTitle: "メッセージ・メールの添付ファイルと検索索引",
        .sysCompMessagesExplanation: "長いトーク履歴やメールアカウント内に蓄積された動画・写真キャッシュおよびSpotlight索引。",
        .sysCompMessagesAction: "設定 → 一般 → iPhoneストレージ → メッセージ → 大容量の添付ファイルを確認",
        .sysCompOtaTitle: "ダウンロード済みの未適用iOSアップデート",
        .sysCompOtaExplanation: "夜間に自動ダウンロードされ、インストールまたは削除待ちになっているiOS更新パッケージ。",
        .sysCompOtaAction: "設定 → 一般 → iPhoneストレージ → iOSアップデート → アップデートを削除",
        .sysCompFilesTitle: "「このiPhone内」とクラウド同期の一時領域",
        .sysCompFilesExplanation: "ダウンロード内の古いアーカイブ、重複書き出しファイル、クラウドドライブの一時ファイル。",
        .sysCompFilesAction: "ClearMyiPhoneの「ファイル」タブで直接整理可能（1タップ隔離復元対応）",
        .sysCompVoicesTitle: "音声・翻訳パック・オンデバイスMLモデル",
        .sysCompVoicesExplanation: "ダウンロード済みの高品質音声、オフライン翻訳辞書、キーボード音声入力モデル。",
        .sysCompVoicesAction: "設定 → 一般 → iPhoneストレージ → システム音声",
        .sysCompApfsTitle: "APFSパージ可能システムキャッシュとログ",
        .sysCompApfsExplanation: "ストリーミング一時領域、クラウド写真サムネイル、APFS cache_delete対象の診断ログ。",
        .sysCompApfsAction: "容量不足時またはiPhoneの完全な再起動によってiOSが自動的に解放します",
        .sysStep1RemoveOtaAndTrash: "1. 未適用OTAと「最近削除した項目」を空にする: 設定 → 一般 → iPhoneストレージから不要なiOSアップデートを削除し、「写真」と「ファイル」の「最近削除した項目」を空にします。",
        .sysStep2PurgeSafariCaches: "2. SafariのWebサイトキャッシュを消去: 設定 → アプリ → Safari → 履歴とWebサイトデータを消去から数GBのキャッシュを解放します。",
        .sysStep3RestartForCacheDelete: "3. APFS cache_deleteを実行: iPhoneの電源を完全に切り、30秒待ってから再起動すると、滞留したシステムデータや一時ログが一掃されます。",
        .sysDiagRunawayHeadline: "iOSシステムデータの異常な肥大化 ({0})",
        .sysDiagRunawaySummary: "メディア以外のシステム領域がiOS 17〜26で報告されているシステムデータ肥大化パターン（35〜60 GB以上の未解放APFSキャッシュ、未適用OTA、未消去の削除キュー）に一致しています。",
        .sysDiagStagingHeadline: "未解放のAPFSパージ可能キャッシュが {0}",
        .sysDiagStagingSummary: "パージ可能な一時キャッシュ、未適用のOTA更新ファイル、または「最近削除した項目」の待機データが溜まっています。",
        .sysDiagHealthyHeadline: "システムデータとAPFSキャッシュは健全です",
        .sysDiagHealthySummary: "パージ可能キャッシュ（{0}）はiOSの通常範囲内です。異常なシステムデータ肥大化は見られません。",
        .cleanupHistoryCardTitle: "整理履歴・1タップ復元・ログ書き出し (.txt)",
        .cleanupHistorySummaryLine: "{0} 回 · 合計 {1} 確保済み",
        .schedulesHeader: "スキャン通知・容量不足アラート・ショートカット",
        .scheduledReminderTitle: "定期スキャン通知（自動削除は一切しません）",
        .cadenceOffTitle: "オフ",
        .cadenceWeeklyTitle: "毎週",
        .cadenceMonthlyTitle: "毎月",
        .cadenceOffDesc: "手動スキャンのみ — バックグラウンド通知なし",
        .cadenceWeeklyDesc: "毎週日曜 10:00 · 通知のみで自動削除は一切しません",
        .cadenceMonthlyDesc: "毎月1日 10:00 · 通知のみで自動削除は一切しません",
        .lowStorageAlertTitle: "空き容量低下アラートのしきい値",
        .thresholdGBLabel: "{0} GB",
        .lowStorageAlertNotificationTitle: "iPhoneの空き容量低下（残り {0}）",
        .lowStorageAlertBodyWithReclaim: "空き容量が残り {0} です（アラート設定 {1} 未満）。約 {2} の整理候補を端末内で確認できます。承認なしに削除されることはありません。",
        .lowStorageAlertBodyScanPrompt: "空き容量が残り {0} です（アラート設定 {1} 未満）。スマートスキャンを実行して写真、4K動画、ダウンロードを確認しましょう。",
        .scheduledNotificationTitle: "ClearMyiPhone ストレージ定期チェック",
        .scheduledNotificationBody: "新しい連写写真、4K動画、ダウンロードをiPhone内で確認しましょう。確認なしに削除されることはありません。",
        .shortcutsReadyTitle: "Appleショートカット・アクションボタン対応",
        .shortcutsReadyBody: "内蔵ショートカットアクション:「iPhoneストレージ状態を確認」「スワイプ整理を開く」「圧縮できる大容量動画を検索」に対応。",
        .thermalStateTitle: "サーマル状態",
        .thermalNominalTitle: "正常",
        .thermalFairTitle: "やや温かい",
        .thermalSeriousTitle: "高温注意",
        .thermalCriticalTitle: "高温制限中",
        .thermalNominalDesc: "低温でオンデバイス写真解析に最適な状態",
        .thermalFairDesc: "わずかに温かい状態 — 通常のバックグラウンド動作",
        .thermalSeriousDesc: "熱負荷が高めです — 4K動画エンコードの一時停止を推奨",
        .thermalCriticalDesc: "サーマルスロットリング作動中 — iPhoneが冷めるまでお待ちください",
        .powerBudgetTitle: "電力モード",
        .lowPowerBadge: "低電力",
        .fullSpeedBadge: "フル速度",
        .lowPowerStatusBody: "バッテリー節約のため並列スキャン数を抑制中",
        .fullSpeedStatusBody: "ハードウェアPOPCNT dHashが最高効率で稼働中",
        .cleanupHistorySheetTitle: "整理履歴と復元",
        .cleanupLedgerEyebrow: "ローカル整理履歴ログ",
        .cleanupBatchesBadge: "{0} 件",
        .cleanupLedgerHeroBody: "デバイス内の整理で確保した合計容量 · 写真は30日間「最近削除した項目」に保持され、ダウンロードは隔離庫から1タップで復元できます。",
        .exportPlainTextLogButton: "テキスト形式の整理ログを書き出す (.txt)",
        .noCleanupsRecordedTitle: "整理履歴はまだありません",
        .noCleanupsRecordedBody: "写真の整理、HEVC動画圧縮、ダウンロード整理を実行すると、復元ステータス付きでここに記録されます。",
        .exportTxtButton: ".txt書き出し",
        .restoreFilesButton: "ファイルを復元",
        .cleanupKindPhotoDeclutter: "写真の整理",
        .cleanupKindSwipeDeclutter: "スワイプ整理",
        .cleanupKindVideoCompression: "HEVC動画圧縮",
        .cleanupKindPhotoSqueeze: "写真・画像の軽量化",
        .cleanupKindLiveToStill: "Live Photo → 静止画",
        .cleanupKindFilesCleanup: "ファイル・ダウンロード整理",
        .recoveryBadgeRecentlyDeletedDaysLeft: "iOS「写真」で復元可能（残り{0}日）",
        .recoveryBadgeRecentlyDeletedExpired: "iOS「写真」の30日間復元期間が終了",
        .recoveryBadgeQuarantinedCount: "1タップ復元可能（{0}件を隔離中）",
        .recoveryBadgeRestored: "元の保存場所へ復元済み",
        .recoveryBadgeOptimizedCopySaved: "軽量コピー保存済み · 元データは最近削除した項目（30日）",
        .recoveryBadgeDemoSimulated: "デモシミュレーション · 実機モードでは30日間復元可能",
        .logAuditHeaderTitle: "ClearMyiPhone ローカル整理監査ログ",
        .logAuditGeneratedLine: "作成日時: {0}",
        .logAuditLifetimeReclaimedLine: "累計確保容量: {0}",
        .logAuditTotalBatchesLine: "合計バッチ数: {0}",
        .logAuditNoEntriesLine: "整理履歴はまだ記録されていません。",
        .logAuditItemsAndReclaimedLine: "  項目数: {0} · 確保容量: {1}",
        .logAuditRecoveryLine: "  復元状態: {0}",
        .protectedVaultSheetTitle: "保護庫とデモモード",
        .syntheticDemoLibraryTitle: "合成デモライブラリ",
        .syntheticDemoLibraryBody: "生成サムネイルとシミュレーション動作で、iPhone 16 Proの検出デモを安全に体験できます。",
        .zeroNetworkTitle: "通信ゼロ · 100%デバイス内処理",
        .zeroNetworkBody: "ClearMyiPhoneは解析SDKゼロ、ネットワーク通信ゼロ、クラウドへの写真送信ゼロで動作します。知覚dHashとラプラシアン鮮明度の計算はすべて端末メモリ内だけで完結します。",
        .protectedExclusionsHeader: "保護された除外項目",
        .protectedExclusionsEmptyBody: "写真、連写、ダウンロード項目の緑の盾アイコンをタップすると、大切な身分証や領収書、思い出の写真を今後のスキャン対象から永久に除外できます。",

        .shortcutCheckStorageTitle: "iPhoneストレージ状態を確認",
        .shortcutCheckStorageDesc: "iPhoneの空き容量、APFSパージ可能キャッシュ、システムデータの健全性を100%端末内で確認します。",
        .shortcutCheckStorageShortTitle: "ストレージ状態",
        .shortcutOpenSwipeTitle: "スワイプ整理を開く",
        .shortcutOpenSwipeDesc: "ClearMyiPhoneを左右スワイプの高速写真仕分けデッキで直接開きます。",
        .shortcutOpenSwipeShortTitle: "スワイプ整理",
        .shortcutFindVideosTitle: "圧縮できる大容量動画を検索",
        .shortcutFindVideosDesc: "ClearMyiPhoneをハードウェアHEVC動画圧縮＆Live Photo最適化画面で直接開きます。",
        .shortcutFindVideosShortTitle: "動画を圧縮",
        .shortcutStorageHealthSummary: "空き容量 {0}（使用率 {1}%、使用済み {2}、APFSパージ可能キャッシュ {3}）。{4}。",

        .toastDemoLoaded: "デモライブラリを読み込みました — 削除や統合は安全にシミュレートされます",
        .toastEnableNotificationsInSettings: "リマインダーを予約するにはiOSの「設定」で通知を許可してください",
        .toastReminderScheduled: "定期スキャン通知（{0}）を設定しました",
        .toastReminderOff: "定期スキャン通知をオフにしました",
        .toastLowStorageAlertSet: "空き容量低下アラートを {0} に設定しました",
        .toastLowStorageAlertOff: "空き容量低下アラートをオフにしました",
        .toastSimulatedRestoreQuarantined: "隔離ファイル {0} 件の復元をシミュレートしました",
        .toastRestoredQuarantined: "{0} 件の隔離ファイルを元のフォルダへ復元しました",
        .toastSimulatedSwipeTrash: "{0} 件（{1}）の「最近削除した項目」への移動をシミュレートしました",
        .toastMovedSwipeTrash: "{0} 件をiOS「最近削除した項目」へ移動しました（30日間復元可能）",
        .toastTrashCancelled: "移動をキャンセルしました",
        .progressHevcEncoding: "「{0}」をハードウェアHEVCでエンコード中…",
        .toastSimulatedHevcSaved: "HEVC圧縮シミュレーション: {0}（{1}%）を削減",
        .toastHevcSaved: "HEVC圧縮で {0}（{1}%）を削減しました",
        .progressExtractingStills: "{0} 件のLive Photosからフル解像度静止画を抽出中…",
        .toastSimulatedLiveToStill: "{0} 件のLive Photos → 静止画変換をシミュレート（{1} 削減）",
        .toastExtractedStills: "{0} 枚の鮮明な静止画を抽出 · {1} を削減",
        .progressSqueezingPhotos: "{0} 枚の大容量写真をImageIOで軽量化中…",
        .toastSimulatedPhotoSqueeze: "ImageIO軽量化シミュレーション: {1} 枚で {0} を削減",
        .toastPhotoSqueezed: "{0} 枚の写真を軽量化 · {1} を削減",
        .toastPhotosAlreadyCompact: "写真はすでに十分に圧縮されています",
        .toastSimulatedFileSqueeze: "{0} の軽量化シミュレーション: {1}（{2}%）を削減",
        .toastFileSqueezed: "{0} を軽量化: {1}（{2}%）を削減",
        .toastDemoCalendarScanned: "カレンダーを端末内スキャン — スパム警告 {0} 件を検出",
        .toastGrantCalendarAccess: "スパム招待を検査するには「設定」でカレンダーへのアクセスを許可してください",
        .toastCalendarScanComplete: "カレンダースキャン完了 · スパム検出 {0} 件",
        .toastSimulatedPurgeSpam: "スパム予定 {0} 件の削除をシミュレートしました",
        .toastPurgedSpamEvents: "スパム予定 {0} 件を削除しました",
        .toastPurgeSpamFailed: "スパム予定の削除に失敗しました: {0}",
        .toastContactsScanDemo: "重複グループ {0} 件・未入力の連絡先 {1} 件を検出",
        .toastGrantContactsAccess: "重複を検出するには「設定」で連絡先へのアクセスを許可してください",
        .toastDemoMergedContacts: "{0} を保存し、{1} 件の重複統合をシミュレートしました",
        .toastMergedContacts: "バックアップ保存（{0} 件）後に {1} グループを統合しました",
        .toastDemoRemovedIncompleteContacts: ".vcf保存後に空の連絡先 {0} 件の削除をシミュレートしました",
        .toastRemovedIncompleteContacts: ".vcfバックアップ後に空の連絡先 {0} 件を整理しました",
        .toastDemoRestoredContacts: "{1} から連絡先 {0} 件の復元をシミュレートしました",
        .toastRestoredContacts: ".vcfスナップショットから連絡先 {0} 件を復元しました",
        .toastRestoreContactsFailed: "復元に失敗しました: {0}",
        .toastStrippedPhotoMetadata: "GPS・EXIF・MakerAppleメタデータを端末内で削除しました",
        .toastCouldNotScrubPDF: "PDFのメタデータを削除できませんでした",
        .toastStrippedPDFMetadata: "PDFの作成者・作成ソフト情報を削除しました",
        .toastClipboardEmpty: "クリップボードが空です — 先にURLをコピーしてください",
        .toastStrippedTrackingTags: "コピーしたURLから追跡パラメータ {0} 個を除去しました",
        .toastLinkAlreadyClean: "追跡パラメータは含まれていません（クリーンなURLです）",
        .toastClipboardWiped: "クリップボードを消去しました",
        .toastProtectedInVault: "「{0}」を保護庫に追加しました",
        .toastSimulatedMediaDeleted: "{0} 件（{1}）の「最近削除した項目」への移動をシミュレートしました",
        .toastMovedMediaToRecentlyDeleted: "{0} 件をiOS「最近削除した項目」へ移動しました（30日間復元可能）",
        .toastCleanupCancelled: "整理をキャンセルしました",
        .toastSimulatedFilesQuarantined: "{0} 件のファイル（{1}）の隔離をシミュレートしました",
        .toastFilesQuarantined: "{0} 件のファイル（{1}）を隔離庫へ移動 · 1タップで復元可能",
        .errorImageUnreadable: "ImageIO圧縮用の画像データを読み込めませんでした。",
        .errorImageDestinationFailed: "ImageIO HEIC/JPEGエンコーダを初期化できませんでした。",
        .errorImageEncodeFailed: "圧縮されたHEIC/JPEG画像の書き出しに失敗しました。",
        .errorImageAlreadyOptimal: "画像はすでに最適に圧縮されているため、元のファイルを保持しました。",
        .errorContactsEmptyVCard: "有効な.vcfバックアップなしでは連絡先を変更しません。",
        .errorContactsInvalidVCard: "バックアップデータに有効なBEGIN:VCARDヘッダが含まれていません。",
        .errorScrubImageUnreadable: "メタデータ削除用の画像ピクセルを読み込めませんでした。",
        .errorScrubDestinationFailed: "クリーン画像エンコーダを初期化できませんでした。",
        .errorScrubFinalizeFailed: "メタデータ削除済み画像の保存に失敗しました。",
        .errorScrubPDFUnreadable: "メタデータ削除用のPDF書類を開けませんでした。",
        .errorMediaAssetNotFound: "写真ライブラリ内に該当アセットが見つかりませんでした。",
        .errorMediaAVAssetUnavailable: "オフラインで利用可能なローカル動画ストリームがありません。",
        .errorMediaExportSessionUnavailable: "この動画用のハードウェアHEVCエンコーダを初期化できませんでした。",
        .errorMediaExportFailed: "動画の圧縮に失敗しました: {0}",
        .errorMediaStillResourceMissing: "Live Photo内のフル解像度静止画リソースが見つかりませんでした。",
        .recoveryBadgePermanentlyRemoved: "完全に削除済み",
        .errorMediaNoSavings: "この動画はすでに十分小さいため、元の動画はそのまま残しました。",
        .scanStageAnalyzedNewest: "最新 {0} 件（全 {1} 件）をデバイス内で解析完了 · 外部送信ゼロ",
        .toastFilesQuarantineFailed: "ファイルを移動できなかったため、何も変更していません。",
        .toastRestoreFailed: "ファイルを復元できませんでした。「ファイル」タブで元のフォルダをもう一度開いてから、やり直してください。",
        .toastOriginalsKept: "小さいコピーを保存しました。元のファイルは残っているため、空き容量はまだ増えていません。",
        .confirmPurgeSpamTitle: "カレンダーの予定 {0} 件を削除しますか？",
        .confirmPurgeSpamBody: "今後の繰り返しもすべて削除されます。カレンダーの予定はこのアプリでは復元できません。",
        .confirmMergeContactsTitle: "連絡先 {0} グループを統合しますか？",
        .confirmMergeContactsBody: "先に .vcf バックアップを保存します。アプリは連絡先のメモを読み取れないため、統合される重複分のメモは失われます。",
        .confirmRemoveShellsTitle: "空の連絡先 {0} 件を削除しますか？",
        .confirmRemoveShellsBody: "電話番号、メール、住所、写真のいずれもない連絡先です。先に .vcf バックアップを保存します。",
        .confirmRestoreContactsTitle: "足りない連絡先を復元しますか？",
        .confirmRestoreContactsBody: "このバックアップのうち、今の連絡先にないものだけを追加します。既存の連絡先は変わりません。",
        .emptyQuarantineButton: "隔離庫を空にする（{0}）",
        .confirmEmptyQuarantineTitle: "隔離中のファイルを完全に削除しますか？",
        .confirmEmptyQuarantineBody: "{0} の空き容量が増えます。削除後は復元できません。",
        .toastQuarantineEmptied: "隔離庫から {0} を解放しました"
    ]

    // MARK: - 6. Simplified Chinese (zh-Hans)

    private nonisolated static let simplifiedChineseTable: [L10nKey: String] = [
        .appBrandName: "ClearMyiPhone",
        .recBadge: "REC",
        .uhd4KBadge: "4K",
        .liveBadge: "实况",
        .webCalBadge: "订阅",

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

        .percentValue: "{0}%",
        .approxValue: "~{0}",
        .positiveValue: "+{0}",
        .negativeValue: "-{0}",
        .negativePercentParen: "(-{0}%)",
        .buttonWithCount: "{0} ({1})",
        .countWithLabel: "{0} {1}",
        .pairSeparatedByDot: "{0} · {1}",
        .bulletItemLine: "• {0}",
        .beforeToAfterLine: "{0} → {1}",
        .beforeToApproxAfterPercentLine: "{0} → ~{1} (-{2}%)",
        .resolutionBeforeToApproxAfterPercentLine: "{0} · {1} → ~{2} (-{3}%)",
        .whySafeLine: "安全保障：{0}",
        .reclaimAmountLine: "可释放 {0}",
        .selectedCountSummary: "已选 {0} 项",
        .cardsCountBadge: "{0} 张",
        .categoryItemsSelectedSummary: "{0} 项 · 已选 {1} 项",
        .systemDefaultWithLanguage: "跟随系统默认 ({0})",
        .usedPercentFullBadge: "已用 {0}%",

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
        .scanStageIdleComplete: "100% 本地扫描完成 · 零云端上传",
        .scanStageDemoSummary: "发现 {0} 项媒体 · {1} 组连拍 · 100% 本机处理",
        .scanStageComputingDHash: "正在计算 64 位感知 dHash 指纹…",
        .scanStageEvaluatingSharpness: "正在评估拉普拉斯边缘锐度与 4K 码率…",
        .scanStageRankingBestShots: "正在优选最佳照片并过滤保护库…",
        .scanStageNeedPermission: "请授权访问照片图库，或体验演示图库",
        .scanStagePreparingPhotoKit: "正在准备本机 PhotoKit 扫描…",
        .scanStageAnalyzingProgress: "正在本机分析第 {0} / {1} 项…",
        .scanStageAnalyzedTotal: "已在本地分析 {0} 项 · 零数据上传",

        .fallbackPhotoTitle: "iPhone 照片",
        .fallbackScreenshotTitle: "iPhone 截屏",
        .fallbackVideoTitle: "iPhone 视频片段",
        .fallbackLivePhotoTitle: "实况照片",
        .subtitleScreenRecording: "屏幕录制 · {0}",
        .subtitlePNGScreenshot: "PNG 截屏 · {0}",
        .subtitleVideoResolution: "{0} · 视频",
        .subtitleSoftFocus: "清晰度 {0} / 100 · 对焦偏软",
        .subtitleLivePhotoResolution: "实况照片 · {0}",
        .subtitlePhotoResolutionSharpness: "{0} · 清晰度 {1}",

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
        .swipeFilterRecent: "最近",
        .swipeFilterScreenshots: "截屏",
        .swipeStagedAndKeptSummary: "{0} 待删 · {1} 保留",
        .swipeRemainingInDeckSummary: "本组剩余 {0} 张",
        .swipeStampKeep: "保留",
        .swipeStampStageTrash: "加入待删",
        .keepProtectedInVaultAccessibility: "移入保护库永久排除",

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
        .burstGroupsCountSummary: "{0} 组连拍 · 最佳照片始终安全保留",
        .dHashThresholdBadge: "dHash ≤ 10 位",
        .sharpnessScoreBadge: "锐度 {0}",
        .clusterWindowSeconds: "{0} 张连拍 · 间隔 {1} 秒",
        .clusterWindowMinutes: "{0} 张相似照片 · 间隔 {1} 分钟",
        .clusterWindowDuplicates: "{0} 张重复副本",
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
        .removeSelectedFilesDemoMessage: "演示模式 — 模拟将 {0} 个文件（{1}）移入隔离区。",
        .removeSelectedFilesLiveMessage: "{0} 个文件（{1}）将移入本地恢复隔离区，支持随时一键恢复。",
        .sha256DuplicateOfLine: "SHA-256 = {0}",
        .demoFolderDownloadsLabel: "我的 iPhone / 下载项",
        .demoFolderDocumentsLabel: "我的 iPhone / 文稿",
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
        .calendarScanPromptBody: "在本地扫描 EventKit 日历数据，识别恶意 .ics 订阅、虚假安全恐吓提醒与钓鱼域名。",
        .calendarZeroThreatsBody: "未检测到恶意日历订阅或钓鱼警告日程。",
        .subscribedCalendarDeleteGuide: "设置 → App → 日历 → 日历账户 → 已订阅的日历（“{0}”）→ 删除账户。",
        .calendarReasonScarewareBadge: "恐吓 / 钓鱼文本",
        .calendarReasonSuspiciousDomainBadge: "可疑链接域名",
        .calendarReasonRogueSubscribedBadge: "恶意订阅日历",
        .calendarReasonDailySpamBadge: "高频每日垃圾提醒",
        .calendarMatchedKeywordIndicator: "命中关键词：“{0}”",
        .calendarPhishingTLDIndicator: "可疑钓鱼域名 ({0})",
        .calendarSubscribedIndicator: "订阅源：{0}",
        .calendarDailyAlertIndicator: "高频每日重复提醒",
        .safariHygieneHeader: "Safari 网页推送与网站数据清理",
        .safariHygieneBody: "拦截恶意主屏幕网页通知，并释放数 GB 的 Safari 网站缓存数据。",
        .safariGuideStep1: "1. 设置 → 通知 → 向下滚动至网页应用 / Safari 网站 → 关闭陌生域名的通知权限。",
        .safariGuideStep2: "2. 设置 → App → Safari 浏览器 → 清除历史记录与网站数据（或进入“高级 → 网站数据”按站点清理）。",
        .safariGuideStep3: "3. 设置 → App → Safari 浏览器 → 开启“阻止弹出式窗口”与“欺骗性网站警告”。",
        .contactsMergerHeader: "智能通讯录去重合并",
        .contactsSafetyPledge: "强制安全机制：任何合并或清理前自动保存带时间戳的 .vcf 备份。",
        .backupAndMergeButton: "备份并合并",
        .cleanEmptyShellsButton: "清理空白名片",
        .latestVcfSnapshotLabel: "最新 .vcf 恢复快照",
        .contactUnnamedPlaceholder: "（未命名联系人）",
        .contactMergedPlaceholder: "合并联系人",
        .contactMatchSharedPhone: "相同电话号码",
        .contactMatchSharedEmail: "相同电子邮箱",
        .contactMatchIdenticalName: "相同姓名",
        .contactMatchDuplicateFields: "重复的联系人字段",
        .contactIncompleteMissingName: "缺少姓名",
        .contactIncompleteMissingReachability: "无电话或邮箱",
        .contactClusterHeaderLine: "{0} · {1}",
        .contactClusterDetailLine: "{0} · {1} 个电话 / {2} 个邮箱",
        .vcfBackupSummaryLine: "{0} 位联系人 · {1}",
        .exifScrubberHeader: "EXIF / GPS 抹除与链接净化",
        .scrubPhotoExifButton: "抹除照片 EXIF",
        .scrubPdfButton: "抹除 PDF 元数据",
        .shareCleanButton: "分享纯净文件",
        .privacyTagExactGPS: "精确 GPS 定位坐标",
        .privacyTagExactGPSWithSample: "精确 GPS 定位坐标 ({0})",
        .privacyTagExifSummary: "镜头型号、序列号与拍摄时间（{0} 项 EXIF 标签）",
        .privacyTagDeviceSummary: "iPhone 机型与 MakerApple 厂商信息（{0} 项标签）",
        .clipboardSanitizerHeader: "剪贴板追踪链接净化器",
        .cleanCopiedLinkButton: "净化已复制链接",
        .wipeClipboardButton: "清空剪贴板",
        .removedTrackingParamsLine: "− {0}",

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
        .trendCat4KVideos: "4K 视频",
        .trendCatScreenshots: "截屏",
        .trendCatSimilarBursts: "相似与连拍",
        .trendCatLivePhotos: "实况照片",
        .trendCatBlurryShots: "模糊废片",
        .trendCatDownloadsFiles: "下载项与文件",
        .trendNoChange: "无变化",
        .unmaskingSystemDataHeader: "揭秘 iOS“系统数据”",
        .severityHealthyBadge: "占用正常",
        .severityStagingBadge: "暂存缓存偏高",
        .severityRunawayBadge: "检测到系统数据异常膨胀",
        .openIOSSettingsButton: "打开 iOS 设置",
        .scopeCleanableInApp: "可在应用内清理",
        .scopeRequiresIOSSettings: "需在 iOS 设置中操作",
        .showAllSystemDataBuckets: "查看全部 6 项系统数据组成",
        .showFewerBuckets: "收起列表",
        .sysFootprintRangeGB: "{0}–{1} GB",
        .sysCompSafariTitle: "Safari 网站数据与离线缓存",
        .sysCompSafariExplanation: "访问过的网站在本地保存的 IndexedDB 数据库、Service Worker 缓存与媒体缓冲。",
        .sysCompSafariAction: "设置 → App → Safari 浏览器 → 清除历史记录与网站数据",
        .sysCompMessagesTitle: "信息与邮件索引附件",
        .sysCompMessagesExplanation: "长对话与邮件账户中缓存的视频、照片附件以及聚焦搜索索引。",
        .sysCompMessagesAction: "设置 → 通用 → iPhone 储存空间 → 信息 → 查看大附件",
        .sysCompOtaTitle: "已下载待安装的 iOS 系统更新",
        .sysCompOtaExplanation: "夜间自动下载但尚未安装或删除的无线 iOS 更新安装包。",
        .sysCompOtaAction: "设置 → 通用 → iPhone 储存空间 → iOS 更新 → 删除更新（或安装）",
        .sysCompFilesTitle: "“我的 iPhone”与云盘同步暂存文件",
        .sysCompFilesExplanation: "下载项中遗忘的压缩包、重复导出文件以及本地云盘暂存副本。",
        .sysCompFilesAction: "可直接在 ClearMyiPhone →“文件”页清理（支持隔离区一键恢复）",
        .sysCompVoicesTitle: "语音包、离线翻译与端侧机器学习模型",
        .sysCompVoicesExplanation: "已下载的神经网络语音、离线翻译语言包与键盘听写模型。",
        .sysCompVoicesAction: "设置 → 通用 → iPhone 储存空间 → 系统语音",
        .sysCompApfsTitle: "APFS 可清除系统缓存与诊断日志",
        .sysCompApfsExplanation: "被 APFS cache_delete 标记为可清除的流媒体缓冲、云端缩略图及诊断日志。",
        .sysCompApfsAction: "空间不足时由 iOS 自动回收，也可通过完整重启 iPhone 立即触发释放",
        .sysStep1RemoveOtaAndTrash: "1. 清理待安装更新并清空最近删除：前往“设置 → 通用 → iPhone 储存空间”删除未安装的 iOS 更新包，并清空“照片 → 最近删除”与“文件 → 最近删除”。",
        .sysStep2PurgeSafariCaches: "2. 清除 Safari 网站缓存：前往“设置 → App → Safari 浏览器 → 清除历史记录与网站数据”，释放数 GB 的站点缓存。",
        .sysStep3RestartForCacheDelete: "3. 触发 APFS cache_delete 回收：将 iPhone 完全关机，等待 30 秒后重新开机，让 iOS 自动清理残留的系统数据与暂存日志。",
        .sysDiagRunawayHeadline: "检测到异常 iOS 系统数据膨胀（{0}）",
        .sysDiagRunawaySummary: "你的非媒体系统缓存体积符合 iOS 17–26 常见的“系统数据”膨胀特征（35–60 GB 以上未回收的 APFS 暂存缓存、待安装 OTA 更新包或未清空的最近删除队列）。",
        .sysDiagStagingHeadline: "{0} 未回收的 APFS 可清除缓存",
        .sysDiagStagingSummary: "iOS 当前保留了较多待回收的可清除缓存、待安装系统更新包或“最近删除”媒体队列。",
        .sysDiagHealthyHeadline: "系统数据与 APFS 缓存状态健康",
        .sysDiagHealthySummary: "当前可清除缓存（{0}）处于 iOS 正常运行范围内，未发现异常系统数据膨胀。",
        .cleanupHistoryCardTitle: "清理历史、一键恢复与日志导出 (.txt)",
        .cleanupHistorySummaryLine: "{0} 批次 · 累计释放 {1}",
        .schedulesHeader: "定时扫描提醒、低空间预警与快捷指令",
        .scheduledReminderTitle: "定时扫描提醒（绝不在后台自动删除）",
        .cadenceOffTitle: "关闭",
        .cadenceWeeklyTitle: "每周",
        .cadenceMonthlyTitle: "每月",
        .cadenceOffDesc: "仅手动扫描 — 无后台通知提醒",
        .cadenceWeeklyDesc: "每周日 10:00 · 仅提醒审阅，绝不自动删除",
        .cadenceMonthlyDesc: "每月 1 日 10:00 · 仅提醒审阅，绝不自动删除",
        .lowStorageAlertTitle: "低存储空间预警阈值",
        .thresholdGBLabel: "{0} GB",
        .lowStorageAlertNotificationTitle: "iPhone 存储空间不足（仅剩 {0}）",
        .lowStorageAlertBodyWithReclaim: "可用空间仅剩 {0}（低于 {1} 预警线）。本地约有 ~{2} 空间可供审阅释放，未经确认绝不删除。",
        .lowStorageAlertBodyScanPrompt: "可用空间仅剩 {0}（低于 {1} 预警线）。请运行本地智能扫描以检查照片、4K 视频与下载项。",
        .scheduledNotificationTitle: "ClearMyiPhone 存储空间定期体检",
        .scheduledNotificationBody: "在本地审阅新增连拍照片、4K 视频与下载项，未经你的确认绝不删除任何内容。",
        .shortcutsReadyTitle: "支持 Apple 快捷指令、操作按钮与轻点背面",
        .shortcutsReadyBody: "内置快捷指令动作：“检查 iPhone 存储健康”、“打开滑动快筛”与“查找可压缩的大视频”。",
        .thermalStateTitle: "机身温控状态",
        .thermalNominalTitle: "正常",
        .thermalFairTitle: "微温",
        .thermalSeriousTitle: "偏热",
        .thermalCriticalTitle: "过热降频",
        .thermalNominalDesc: "机身凉爽，适合本地高速照片分析",
        .thermalFairDesc: "机身微温 — 属于正常后台活动",
        .thermalSeriousDesc: "热负载较高 — 建议暂停 4K 视频重编码",
        .thermalCriticalDesc: "温控降频已生效 — 请先让 iPhone 降温",
        .powerBudgetTitle: "电源性能模式",
        .lowPowerBadge: "低电量模式",
        .fullSpeedBadge: "全速运行",
        .lowPowerStatusBody: "已自动限制并发批处理以节省电量",
        .fullSpeedStatusBody: "硬件级 POPCNT dHash 正以全速高效运行",
        .cleanupHistorySheetTitle: "清理历史与恢复",
        .cleanupLedgerEyebrow: "本地清理台账",
        .cleanupBatchesBadge: "{0} 批次",
        .cleanupLedgerHeroBody: "通过本地清理累计释放 · 照片在 iOS“最近删除”保留 30 天，下载文件在本地隔离区支持一键恢复。",
        .exportPlainTextLogButton: "导出纯文本清理日志 (.txt)",
        .noCleanupsRecordedTitle: "暂无清理记录",
        .noCleanupsRecordedBody: "每次照片清理、HEVC 视频压缩或下载项整理都会在本地记录于此，并附带恢复状态。",
        .exportTxtButton: "导出 .txt",
        .restoreFilesButton: "恢复文件",
        .cleanupKindPhotoDeclutter: "照片智能清理",
        .cleanupKindSwipeDeclutter: "滑动快筛清理",
        .cleanupKindVideoCompression: "HEVC 视频压缩",
        .cleanupKindPhotoSqueeze: "照片与图片瘦身",
        .cleanupKindLiveToStill: "实况照片 → 静态照片",
        .cleanupKindFilesCleanup: "文件与下载项清理",
        .recoveryBadgeRecentlyDeletedDaysLeft: "可在 iOS“照片”中恢复（剩余 {0} 天）",
        .recoveryBadgeRecentlyDeletedExpired: "iOS“照片”30 天恢复期已过",
        .recoveryBadgeQuarantinedCount: "支持一键恢复（已隔离 {0} 个文件）",
        .recoveryBadgeRestored: "已恢复至原位置",
        .recoveryBadgeOptimizedCopySaved: "已保存精简副本 · 原件在最近删除保留 30 天",
        .recoveryBadgeDemoSimulated: "演示模拟 · 实机模式下支持 30 天内恢复",
        .logAuditHeaderTitle: "ClearMyiPhone 本地清理审计日志",
        .logAuditGeneratedLine: "生成时间：{0}",
        .logAuditLifetimeReclaimedLine: "累计净释放空间：{0}",
        .logAuditTotalBatchesLine: "累计清理批次：{0}",
        .logAuditNoEntriesLine: "暂无已记录的清理操作。",
        .logAuditItemsAndReclaimedLine: "  项目数：{0} · 释放空间：{1}",
        .logAuditRecoveryLine: "  恢复状态：{0}",
        .protectedVaultSheetTitle: "受保护排除库与模式",
        .syntheticDemoLibraryTitle: "合成演示图库",
        .syntheticDemoLibraryBody: "使用程序化缩略图与模拟清理，安全预览 iPhone 16 Pro 的完整检测效果。",
        .zeroNetworkTitle: "零网络请求 · 100% 本地运行",
        .zeroNetworkBody: "ClearMyiPhone 不含任何统计 SDK、无任何网络请求、零云端照片上传。感知 dHash 与拉普拉斯清晰度评分完全在本机内存中运行。",
        .protectedExclusionsHeader: "受保护的排除项",
        .protectedExclusionsEmptyBody: "点按任意照片、连拍或下载文件上的绿色盾牌图标，即可将重要证件、收据或珍贵纪念永久排除在后续扫描之外。",

        .shortcutCheckStorageTitle: "检查 iPhone 存储健康",
        .shortcutCheckStorageDesc: "100% 在本机读取 iPhone 可用空间、APFS 可清除系统缓存与“系统数据”健康状况。",
        .shortcutCheckStorageShortTitle: "存储健康",
        .shortcutOpenSwipeTitle: "打开滑动快筛",
        .shortcutOpenSwipeDesc: "直接打开 ClearMyiPhone 的左右滑卡快速照片整理视图。",
        .shortcutOpenSwipeShortTitle: "滑动快筛",
        .shortcutFindVideosTitle: "查找可压缩的大视频",
        .shortcutFindVideosDesc: "直接打开 ClearMyiPhone 的硬件级 HEVC 视频压缩与实况照片优化器。",
        .shortcutFindVideosShortTitle: "压缩大视频",
        .shortcutStorageHealthSummary: "可用空间 {0}（已用 {1}%，已使用 {2}，APFS 可清除缓存 {3}）。{4}。",

        .toastDemoLoaded: "已加载演示图库 — 所有清理与合并均为安全模拟",
        .toastEnableNotificationsInSettings: "请在 iOS“设置”中开启通知以启用定时提醒",
        .toastReminderScheduled: "已设置本地定时扫描提醒（{0}）",
        .toastReminderOff: "已关闭定时扫描提醒",
        .toastLowStorageAlertSet: "低空间预警已设为 {0}",
        .toastLowStorageAlertOff: "已关闭低空间预警",
        .toastSimulatedRestoreQuarantined: "已模拟恢复 {0} 个隔离文件",
        .toastRestoredQuarantined: "已将 {0} 个隔离文件恢复至原文件夹",
        .toastSimulatedSwipeTrash: "已模拟将 {0} 项（{1}）移入“最近删除”",
        .toastMovedSwipeTrash: "已将 {0} 项移入 iOS“最近删除”（30 天内可恢复）",
        .toastTrashCancelled: "已取消移入最近删除",
        .progressHevcEncoding: "正在使用硬件 HEVC 编码“{0}”…",
        .toastSimulatedHevcSaved: "模拟 HEVC 压缩：节省 {0}（{1}%）",
        .toastHevcSaved: "HEVC 压缩已节省 {0}（{1}%）",
        .progressExtractingStills: "正在从 {0} 张实况照片中提取全分辨率静态图…",
        .toastSimulatedLiveToStill: "模拟将 {0} 张实况照片转为静态图（节省 {1}）",
        .toastExtractedStills: "已提取 {0} 张高清静态照片 · 节省 {1}",
        .progressSqueezingPhotos: "正在使用 ImageIO 瘦身 {0} 张超大照片…",
        .toastSimulatedPhotoSqueeze: "模拟 ImageIO 瘦身：{1} 张照片共节省 {0}",
        .toastPhotoSqueezed: "已瘦身 {0} 张照片 · 节省 {1}",
        .toastPhotosAlreadyCompact: "所选照片已处于高压缩最优状态",
        .toastSimulatedFileSqueeze: "模拟瘦身 {0}：节省 {1}（{2}%）",
        .toastFileSqueezed: "已瘦身 {0}：节省 {1}（{2}%）",
        .toastDemoCalendarScanned: "已在本地扫描日历 — 发现 {0} 项垃圾威胁",
        .toastGrantCalendarAccess: "请在“设置”中授权日历访问以排查垃圾邀请",
        .toastCalendarScanComplete: "日历扫描完成 · 发现 {0} 项垃圾威胁",
        .toastSimulatedPurgeSpam: "已模拟清除 {0} 个垃圾日历系列",
        .toastPurgedSpamEvents: "已清除 {0} 个垃圾日历日程",
        .toastPurgeSpamFailed: "清除垃圾日程失败：{0}",
        .toastContactsScanDemo: "发现 {0} 组重复联系人与 {1} 张空白残缺名片",
        .toastGrantContactsAccess: "请在“设置”中授权通讯录访问以检测重复项",
        .toastDemoMergedContacts: "已保存 {0} 并模拟合并 {1} 组重复联系人",
        .toastMergedContacts: "已备份（{0} 位联系人）并合并 {1} 组重复项",
        .toastDemoRemovedIncompleteContacts: "已备份 .vcf 并模拟清理 {0} 张残缺名片",
        .toastRemovedIncompleteContacts: "已备份 .vcf 并清理 {0} 张残缺名片",
        .toastDemoRestoredContacts: "已模拟从 {1} 恢复 {0} 位联系人",
        .toastRestoredContacts: "已从 .vcf 快照恢复 {0} 位联系人",
        .toastRestoreContactsFailed: "恢复失败：{0}",
        .toastStrippedPhotoMetadata: "已在本地抹除 GPS、EXIF 与 MakerApple 元数据",
        .toastCouldNotScrubPDF: "无法抹除该 PDF 的元数据",
        .toastStrippedPDFMetadata: "已抹除 PDF 作者、创建者与制作程序元数据",
        .toastClipboardEmpty: "剪贴板为空 — 请先复制一个链接",
        .toastStrippedTrackingTags: "已从剪贴板链接中剔除 {0} 个追踪参数",
        .toastLinkAlreadyClean: "链接已十分纯净 — 未发现追踪参数",
        .toastClipboardWiped: "已清空剪贴板",
        .toastProtectedInVault: "已将“{0}”加入保护库",
        .toastSimulatedMediaDeleted: "已模拟将 {0} 项（{1}）移入“最近删除”",
        .toastMovedMediaToRecentlyDeleted: "已将 {0} 项移入 iOS“最近删除”（30 天内可恢复）",
        .toastCleanupCancelled: "清理已取消",
        .toastSimulatedFilesQuarantined: "已模拟将 {0} 个文件（{1}）移入隔离区",
        .toastFilesQuarantined: "已隔离 {0} 个文件（{1}）· 支持一键恢复",
        .errorImageUnreadable: "无法解码图片数据以进行 ImageIO 压缩。",
        .errorImageDestinationFailed: "无法初始化 ImageIO HEIC/JPEG 编码器。",
        .errorImageEncodeFailed: "编码压缩 HEIC/JPEG 图片失败。",
        .errorImageAlreadyOptimal: "该图片已处于紧密压缩状态 — 原件保持不变。",
        .errorContactsEmptyVCard: "缺少有效的非空 .vcf 备份快照，已拒绝修改通讯录。",
        .errorContactsInvalidVCard: "备份数据不包含有效的 BEGIN:VCARD 标头。",
        .errorScrubImageUnreadable: "无法读取图片像素以抹除元数据。",
        .errorScrubDestinationFailed: "无法初始化纯净图片编码器。",
        .errorScrubFinalizeFailed: "写入抹除元数据后的图片失败。",
        .errorScrubPDFUnreadable: "无法打开 PDF 文档以抹除元数据。",
        .errorMediaAssetNotFound: "在照片图库中未找到对应资源。",
        .errorMediaAVAssetUnavailable: "无法离线读取该本地视频流。",
        .errorMediaExportSessionUnavailable: "无法为此视频初始化硬件 HEVC 编码器。",
        .errorMediaExportFailed: "视频压缩失败：{0}",
        .errorMediaStillResourceMissing: "在实况照片中未找到全分辨率静态图像资源。",
        .recoveryBadgePermanentlyRemoved: "已永久删除",
        .errorMediaNoSavings: "此视频已经足够小，原视频保持不变。",
        .scanStageAnalyzedNewest: "已在本地分析最新的 {0} 项（共 {1} 项）· 零数据上传",
        .toastFilesQuarantineFailed: "无法移动这些文件，未做任何更改。",
        .toastRestoreFailed: "无法恢复这些文件。请在“文件”标签页中重新打开其所在文件夹，然后重试。",
        .toastOriginalsKept: "已保存较小的副本。原件仍保留，因此尚未释放空间。",
        .confirmPurgeSpamTitle: "删除 {0} 个日历日程？",
        .confirmPurgeSpamBody: "今后的所有重复日程也会一并删除。本应用无法恢复日历日程。",
        .confirmMergeContactsTitle: "合并 {0} 组联系人？",
        .confirmMergeContactsBody: "会先保存 .vcf 备份。应用无法读取联系人备注，因此被合并的重复联系人的备注将会丢失。",
        .confirmRemoveShellsTitle: "移除 {0} 个空白联系人？",
        .confirmRemoveShellsBody: "这些名片没有电话、邮箱、地址或照片。会先保存 .vcf 备份。",
        .confirmRestoreContactsTitle: "恢复缺少的联系人？",
        .confirmRestoreContactsBody: "仅添加此备份中已不在通讯录里的联系人，现有联系人保持不变。",
        .emptyQuarantineButton: "清空隔离区（{0}）",
        .confirmEmptyQuarantineTitle: "永久删除隔离区中的文件？",
        .confirmEmptyQuarantineBody: "这将释放 {0}。删除后无法恢复这些文件。",
        .toastQuarantineEmptied: "已从隔离区释放 {0}"
    ]
}
