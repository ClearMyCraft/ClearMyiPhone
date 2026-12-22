import Foundation

public enum SystemDataAccessScope: String, Codable, Sendable, Equatable, CaseIterable {
    case cleanableInApp = "Cleanable in App"
    case requiresIOSSettings = "Requires iOS Settings"

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .cleanableInApp: return AppLocalizer.string(.scopeCleanableInApp, locale: locale)
        case .requiresIOSSettings: return AppLocalizer.string(.scopeRequiresIOSSettings, locale: locale)
        }
    }
}

public struct SystemDataComponent: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let symbolName: String
    public let typicalFootprintLabel: String
    public let plainExplanation: String
    public let scope: SystemDataAccessScope
    public let actionHint: String

    public init(
        id: String,
        title: String,
        symbolName: String,
        typicalFootprintLabel: String,
        plainExplanation: String,
        scope: SystemDataAccessScope,
        actionHint: String
    ) {
        self.id = id
        self.title = title
        self.symbolName = symbolName
        self.typicalFootprintLabel = typicalFootprintLabel
        self.plainExplanation = plainExplanation
        self.scope = scope
        self.actionHint = actionHint
    }
}

public enum SystemDataBugSeverity: String, Codable, Sendable, Equatable, CaseIterable {
    case healthy
    case elevatedPurgeableStaging
    case runawaySystemDataCacheBug

    public var badgeTitle: String {
        localizedBadgeTitle(in: .en)
    }

    public func localizedBadgeTitle(in locale: AppLocale) -> String {
        switch self {
        case .healthy: return AppLocalizer.string(.severityHealthyBadge, locale: locale)
        case .elevatedPurgeableStaging: return AppLocalizer.string(.severityStagingBadge, locale: locale)
        case .runawaySystemDataCacheBug: return AppLocalizer.string(.severityRunawayBadge, locale: locale)
        }
    }
}

public struct SystemDataDiagnosis: Sendable, Equatable {
    public let severity: SystemDataBugSeverity
    public let estimatedNonMediaOverheadBytes: Int64
    public let purgeableCacheBytes: Int64
    public let headline: String
    public let plainSummary: String
    public let remediationSteps: [String]

    public init(
        severity: SystemDataBugSeverity,
        estimatedNonMediaOverheadBytes: Int64,
        purgeableCacheBytes: Int64,
        headline: String,
        plainSummary: String,
        remediationSteps: [String]
    ) {
        self.severity = severity
        self.estimatedNonMediaOverheadBytes = max(0, estimatedNonMediaOverheadBytes)
        self.purgeableCacheBytes = max(0, purgeableCacheBytes)
        self.headline = headline
        self.plainSummary = plainSummary
        self.remediationSteps = remediationSteps
    }

    public var isAnomalous: Bool {
        severity != .healthy
    }
}

/// Unmasks iPhone's opaque grey "System Data" storage bar into plain-language named components
/// and detects known iOS 17–26 runaway System Data / OTA / Recently Deleted cache bloat patterns.
public enum SystemDataExplainer {
    /// Threshold (35 GB) above which unaccounted non-media OS/System Data overhead indicates runaway cache bloat.
    public static let runawayOverheadThresholdBytes: Int64 = 35_000_000_000
    /// Threshold (12 GB) above which APFS purgeable system cache indicates heavy pending staging / unpurged queues.
    public static let heavyPurgeableThresholdBytes: Int64 = 12_000_000_000

    public static func components(in locale: AppLocale = .en) -> [SystemDataComponent] {
        [
            SystemDataComponent(
                id: "safari-web-data",
                title: AppLocalizer.string(.sysCompSafariTitle, locale: locale),
                symbolName: "safari.fill",
                typicalFootprintLabel: AppLocalizer.format(.sysFootprintRangeGB, locale: locale, 1, 8),
                plainExplanation: AppLocalizer.string(.sysCompSafariExplanation, locale: locale),
                scope: .requiresIOSSettings,
                actionHint: AppLocalizer.string(.sysCompSafariAction, locale: locale)
            ),
            SystemDataComponent(
                id: "messages-mail-attachments",
                title: AppLocalizer.string(.sysCompMessagesTitle, locale: locale),
                symbolName: "message.fill",
                typicalFootprintLabel: AppLocalizer.format(.sysFootprintRangeGB, locale: locale, 2, 18),
                plainExplanation: AppLocalizer.string(.sysCompMessagesExplanation, locale: locale),
                scope: .requiresIOSSettings,
                actionHint: AppLocalizer.string(.sysCompMessagesAction, locale: locale)
            ),
            SystemDataComponent(
                id: "pending-ota-updates",
                title: AppLocalizer.string(.sysCompOtaTitle, locale: locale),
                symbolName: "arrow.down.circle.fill",
                typicalFootprintLabel: AppLocalizer.format(.sysFootprintRangeGB, locale: locale, 3, 11),
                plainExplanation: AppLocalizer.string(.sysCompOtaExplanation, locale: locale),
                scope: .requiresIOSSettings,
                actionHint: AppLocalizer.string(.sysCompOtaAction, locale: locale)
            ),
            SystemDataComponent(
                id: "local-files-sync-staging",
                title: AppLocalizer.string(.sysCompFilesTitle, locale: locale),
                symbolName: "folder.fill.badge.gearshape",
                typicalFootprintLabel: AppLocalizer.format(.sysFootprintRangeGB, locale: locale, 1, 15),
                plainExplanation: AppLocalizer.string(.sysCompFilesExplanation, locale: locale),
                scope: .cleanableInApp,
                actionHint: AppLocalizer.string(.sysCompFilesAction, locale: locale)
            ),
            SystemDataComponent(
                id: "voice-ml-assets",
                title: AppLocalizer.string(.sysCompVoicesTitle, locale: locale),
                symbolName: "waveform",
                typicalFootprintLabel: AppLocalizer.format(.sysFootprintRangeGB, locale: locale, 2, 9),
                plainExplanation: AppLocalizer.string(.sysCompVoicesExplanation, locale: locale),
                scope: .requiresIOSSettings,
                actionHint: AppLocalizer.string(.sysCompVoicesAction, locale: locale)
            ),
            SystemDataComponent(
                id: "apfs-purgeable-caches",
                title: AppLocalizer.string(.sysCompApfsTitle, locale: locale),
                symbolName: "arrow.triangle.2.circlepath",
                typicalFootprintLabel: AppLocalizer.format(.sysFootprintRangeGB, locale: locale, 4, 20),
                plainExplanation: AppLocalizer.string(.sysCompApfsExplanation, locale: locale),
                scope: .requiresIOSSettings,
                actionHint: AppLocalizer.string(.sysCompApfsAction, locale: locale)
            )
        ]
    }

    /// Diagnoses whether device storage exhibits known iOS System Data runaway bloat or heavy unpurged staging queues.
    public static func diagnose(
        snapshot: StorageSnapshot,
        explicitSystemDataOverheadBytes: Int64? = nil,
        locale: AppLocale = .en
    ) -> SystemDataDiagnosis {
        // Base iOS system partition is typically ~11-13 GB; excess non-media overhead reflects System Data + caches.
        let baseOSBytes: Int64 = 12_000_000_000
        let overhead: Int64
        if let explicitSystemDataOverheadBytes {
            overhead = max(0, explicitSystemDataOverheadBytes)
        } else {
            // iOS gives apps no way to read the size of System Data. The purgeable space is the only part that can be
            // measured, so report that and nothing else rather than guessing a larger number.
            overhead = snapshot.purgeableSystemBytes
        }

        let steps = [
            AppLocalizer.string(.sysStep1RemoveOtaAndTrash, locale: locale),
            AppLocalizer.string(.sysStep2PurgeSafariCaches, locale: locale),
            AppLocalizer.string(.sysStep3RestartForCacheDelete, locale: locale)
        ]

        let overheadText = ByteFormatting.string(fromByteCount: overhead, locale: locale)
        let purgeableText = ByteFormatting.string(fromByteCount: snapshot.purgeableSystemBytes, locale: locale)
        let overheadRatio = Double(overhead) / Double(max(1, snapshot.totalBytes))

        if overhead >= runawayOverheadThresholdBytes || (overhead >= (runawayOverheadThresholdBytes - baseOSBytes) && overheadRatio >= 0.28) {
            return SystemDataDiagnosis(
                severity: .runawaySystemDataCacheBug,
                estimatedNonMediaOverheadBytes: overhead,
                purgeableCacheBytes: snapshot.purgeableSystemBytes,
                headline: AppLocalizer.format(.sysDiagRunawayHeadline, locale: locale, overheadText),
                plainSummary: AppLocalizer.string(.sysDiagRunawaySummary, locale: locale),
                remediationSteps: steps
            )
        }

        if snapshot.purgeableSystemBytes >= heavyPurgeableThresholdBytes {
            return SystemDataDiagnosis(
                severity: .elevatedPurgeableStaging,
                estimatedNonMediaOverheadBytes: overhead,
                purgeableCacheBytes: snapshot.purgeableSystemBytes,
                headline: AppLocalizer.format(.sysDiagStagingHeadline, locale: locale, purgeableText),
                plainSummary: AppLocalizer.string(.sysDiagStagingSummary, locale: locale),
                remediationSteps: steps
            )
        }

        return SystemDataDiagnosis(
            severity: .healthy,
            estimatedNonMediaOverheadBytes: overhead,
            purgeableCacheBytes: snapshot.purgeableSystemBytes,
            headline: AppLocalizer.string(.sysDiagHealthyHeadline, locale: locale),
            plainSummary: AppLocalizer.format(.sysDiagHealthySummary, locale: locale, purgeableText),
            remediationSteps: steps
        )
    }
}
