import Foundation

public enum SystemDataAccessScope: String, Codable, Sendable, Equatable {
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

public enum SystemDataBugSeverity: String, Codable, Sendable, Equatable {
    case healthy
    case elevatedPurgeableStaging
    case runawaySystemDataCacheBug

    public var badgeTitle: String {
        switch self {
        case .healthy:
            return "Normal Footprint"
        case .elevatedPurgeableStaging:
            return "Heavy Staging Cache"
        case .runawaySystemDataCacheBug:
            return "System Data Bloat Detected"
        }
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

    public static func components() -> [SystemDataComponent] {
        [
            SystemDataComponent(
                id: "safari-web-data",
                title: "Safari Website Data & Offline Caches",
                symbolName: "safari.fill",
                typicalFootprintLabel: "1–8 GB",
                plainExplanation: "IndexedDB databases, service-worker caches, and media buffers stored by websites you visit.",
                scope: .requiresIOSSettings,
                actionHint: "Settings → Apps → Safari → Clear History and Website Data"
            ),
            SystemDataComponent(
                id: "messages-mail-attachments",
                title: "Messages & Mail Indexed Attachments",
                symbolName: "message.fill",
                typicalFootprintLabel: "2–18 GB",
                plainExplanation: "Cached videos, photos, and Spotlight indexes inside long message threads and mail accounts.",
                scope: .requiresIOSSettings,
                actionHint: "Settings → General → iPhone Storage → Messages → Review Large Attachments"
            ),
            SystemDataComponent(
                id: "pending-ota-updates",
                title: "Downloaded Pending iOS Software Updates",
                symbolName: "arrow.down.circle.fill",
                typicalFootprintLabel: "3–11 GB",
                plainExplanation: "Staged over-the-air iOS update installers downloaded overnight waiting to be installed or deleted.",
                scope: .requiresIOSSettings,
                actionHint: "Settings → General → iPhone Storage → iOS Update → Delete Update (or Install)"
            ),
            SystemDataComponent(
                id: "local-files-sync-staging",
                title: "On My iPhone & Cloud Sync Staging",
                symbolName: "folder.fill.badge.gearshape",
                typicalFootprintLabel: "1–15 GB",
                plainExplanation: "Forgotten Downloads archives, duplicate exports, and local cloud-drive staging files.",
                scope: .cleanableInApp,
                actionHint: "Clean directly in ClearMyiPhone → Files tab (with 1-tap Quarantine Restore)"
            ),
            SystemDataComponent(
                id: "voice-ml-assets",
                title: "Voices, Translation & On-Device ML Assets",
                symbolName: "waveform",
                typicalFootprintLabel: "2–9 GB",
                plainExplanation: "Downloaded neural voices, offline translation packs, and keyboard dictation models.",
                scope: .requiresIOSSettings,
                actionHint: "Settings → General → iPhone Storage → iOS / System Voices"
            ),
            SystemDataComponent(
                id: "apfs-purgeable-caches",
                title: "APFS Purgeable System Caches & Logs",
                symbolName: "arrow.triangle.2.circlepath",
                typicalFootprintLabel: "4–20 GB",
                plainExplanation: "Streaming buffers, cloud photo derivatives, and diagnostic logs marked purgeable by APFS cache_delete.",
                scope: .requiresIOSSettings,
                actionHint: "Flushed automatically by iOS under storage pressure or after a full iPhone reboot"
            )
        ]
    }

    /// Diagnoses whether device storage exhibits known iOS System Data runaway bloat or heavy unpurged staging queues.
    /// - Parameters:
    ///   - snapshot: Current APFS volume capacity & purgeable snapshot.
    ///   - explicitSystemDataOverheadBytes: Optional known non-media/non-app System Data footprint (or estimated when nil).
    public static func diagnose(
        snapshot: StorageSnapshot,
        explicitSystemDataOverheadBytes: Int64? = nil
    ) -> SystemDataDiagnosis {
        // Base iOS system partition is typically ~11-13 GB; excess non-media overhead reflects System Data + caches.
        let baseOSBytes: Int64 = 12_000_000_000
        let overhead: Int64
        if let explicitSystemDataOverheadBytes {
            overhead = max(0, explicitSystemDataOverheadBytes)
        } else {
            // Conservative observable lower-bound from APFS purgeable cache + excess high-occupancy pressure
            overhead = snapshot.purgeableSystemBytes + (snapshot.usedPercentageInt >= 88 ? 24_000_000_000 : 8_000_000_000)
        }

        let steps = [
            "1. Remove Staged OTA & Empty Trash Queues: Open Settings → General → iPhone Storage to install or delete any downloaded iOS Update package, then empty Photos → Recently Deleted and Files → Recently Deleted.",
            "2. Purge Safari Website Caches: Open Settings → Apps → Safari → Clear History and Website Data (or Advanced → Website Data) to release gigabytes of site caches.",
            "3. Trigger APFS cache_delete Sweep: Restart your iPhone completely (power off, wait 30 seconds, power back on) so iOS flushes orphaned System Data & streaming staging logs."
        ]

        let overheadRatio = Double(overhead) / Double(max(1, snapshot.totalBytes))

        if overhead >= runawayOverheadThresholdBytes || (overhead >= (runawayOverheadThresholdBytes - baseOSBytes) && overheadRatio >= 0.28) {
            return SystemDataDiagnosis(
                severity: .runawaySystemDataCacheBug,
                estimatedNonMediaOverheadBytes: overhead,
                purgeableCacheBytes: snapshot.purgeableSystemBytes,
                headline: "Anomalous iOS System Data Bloat (\(ByteFormatting.string(fromByteCount: overhead)))",
                plainSummary: "Your non-media system cache footprint matches the recurring iOS 17–26 runaway System Data bug (35–60 GB+ of unflushed APFS staging caches, pending OTA packages, or unemptied Recently Deleted queues).",
                remediationSteps: steps
            )
        }

        if snapshot.purgeableSystemBytes >= heavyPurgeableThresholdBytes {
            return SystemDataDiagnosis(
                severity: .elevatedPurgeableStaging,
                estimatedNonMediaOverheadBytes: overhead,
                purgeableCacheBytes: snapshot.purgeableSystemBytes,
                headline: "\(ByteFormatting.string(fromByteCount: snapshot.purgeableSystemBytes)) in Unflushed APFS Purgeable Caches",
                plainSummary: "iOS is holding a large queue of purgeable caches, pending OTA update files, or Recently Deleted media that has not been evicted yet.",
                remediationSteps: steps
            )
        }

        return SystemDataDiagnosis(
            severity: .healthy,
            estimatedNonMediaOverheadBytes: overhead,
            purgeableCacheBytes: snapshot.purgeableSystemBytes,
            headline: "System Data & APFS Caches Look Healthy",
            plainSummary: "Purgeable cache (\(ByteFormatting.string(fromByteCount: snapshot.purgeableSystemBytes))) is within normal iOS operating bounds. No runaway System Data bloat detected.",
            remediationSteps: steps
        )
    }
}
