import Foundation

public enum ScanReminderCadence: String, CaseIterable, Codable, Sendable, Identifiable {
    case off = "Off"
    case weekly = "Weekly"
    case monthly = "Monthly"

    public var id: String { rawValue }

    public var scheduleDescription: String {
        localizedScheduleDescription(in: .en)
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .off: return AppLocalizer.string(.cadenceOffTitle, locale: locale)
        case .weekly: return AppLocalizer.string(.cadenceWeeklyTitle, locale: locale)
        case .monthly: return AppLocalizer.string(.cadenceMonthlyTitle, locale: locale)
        }
    }

    public func localizedScheduleDescription(in locale: AppLocale) -> String {
        switch self {
        case .off:
            return AppLocalizer.string(.cadenceOffDesc, locale: locale)
        case .weekly:
            return AppLocalizer.string(.cadenceWeeklyDesc, locale: locale)
        case .monthly:
            return AppLocalizer.string(.cadenceMonthlyDesc, locale: locale)
        }
    }
}

public enum LowStorageAlertThreshold: String, CaseIterable, Codable, Sendable, Identifiable {
    case off = "Off"
    case gb5 = "5 GB"
    case gb10 = "10 GB"
    case gb20 = "20 GB"

    public var id: String { rawValue }

    public var thresholdBytes: Int64? {
        switch self {
        case .off: return nil
        case .gb5: return 5_000_000_000
        case .gb10: return 10_000_000_000
        case .gb20: return 20_000_000_000
        }
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .off:
            return AppLocalizer.string(.cadenceOffTitle, locale: locale)
        case .gb5:
            return AppLocalizer.format(.thresholdGBLabel, locale: locale, 5)
        case .gb10:
            return AppLocalizer.format(.thresholdGBLabel, locale: locale, 10)
        case .gb20:
            return AppLocalizer.format(.thresholdGBLabel, locale: locale, 20)
        }
    }
}

public struct LowStorageAlertEvaluation: Sendable, Equatable {
    public let shouldAlert: Bool
    public let freeBytes: Int64
    public let thresholdBytes: Int64
    public let alertTitle: String
    public let alertBody: String

    public init(
        shouldAlert: Bool,
        freeBytes: Int64,
        thresholdBytes: Int64,
        alertTitle: String,
        alertBody: String
    ) {
        self.shouldAlert = shouldAlert
        self.freeBytes = freeBytes
        self.thresholdBytes = thresholdBytes
        self.alertTitle = alertTitle
        self.alertBody = alertBody
    }
}

public enum ScanScheduleEvaluator {
    public static func evaluateLowStorage(
        freeBytes: Int64,
        threshold: LowStorageAlertThreshold,
        estimatedReclaimableBytes: Int64,
        locale: AppLocale = .en
    ) -> LowStorageAlertEvaluation {
        guard let limit = threshold.thresholdBytes else {
            return LowStorageAlertEvaluation(
                shouldAlert: false,
                freeBytes: freeBytes,
                thresholdBytes: 0,
                alertTitle: "",
                alertBody: ""
            )
        }

        let triggered = freeBytes < limit
        let freeText = ByteFormatting.string(fromByteCount: freeBytes, locale: locale)
        let thresholdText = threshold.localizedTitle(in: locale)
        let reclaimText = ByteFormatting.string(fromByteCount: max(0, estimatedReclaimableBytes), locale: locale)
        let body: String
        if estimatedReclaimableBytes > 0 {
            body = AppLocalizer.format(.lowStorageAlertBodyWithReclaim, locale: locale, freeText, thresholdText, reclaimText)
        } else {
            body = AppLocalizer.format(.lowStorageAlertBodyScanPrompt, locale: locale, freeText, thresholdText)
        }

        return LowStorageAlertEvaluation(
            shouldAlert: triggered,
            freeBytes: freeBytes,
            thresholdBytes: limit,
            alertTitle: AppLocalizer.format(.lowStorageAlertNotificationTitle, locale: locale, freeText),
            alertBody: body
        )
    }
}
