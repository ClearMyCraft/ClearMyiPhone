import Foundation

public enum ScanReminderCadence: String, CaseIterable, Codable, Sendable, Identifiable {
    case off = "Off"
    case weekly = "Weekly"
    case monthly = "Monthly"

    public var id: String { rawValue }

    public var scheduleDescription: String {
        switch self {
        case .off:
            return "Manual scans only — zero background notifications"
        case .weekly:
            return "Sundays at 10:00 AM · Reminder only, never deletes unattended"
        case .monthly:
            return "1st of each month at 10:00 AM · Reminder only, never deletes unattended"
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
        estimatedReclaimableBytes: Int64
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
        let freeText = ByteFormatting.string(fromByteCount: freeBytes)
        let reclaimText = ByteFormatting.string(fromByteCount: max(0, estimatedReclaimableBytes))
        let body: String
        if estimatedReclaimableBytes > 0 {
            body = "Only \(freeText) free (below your \(threshold.rawValue) alert). Review ~\(reclaimText) ready to reclaim locally — nothing is deleted without your approval."
        } else {
            body = "Only \(freeText) free (below your \(threshold.rawValue) alert). Run a local Smart Scan to check photos, 4K clips, and Downloads."
        }

        return LowStorageAlertEvaluation(
            shouldAlert: triggered,
            freeBytes: freeBytes,
            thresholdBytes: limit,
            alertTitle: "Low iPhone Storage (\(freeText) Free)",
            alertBody: body
        )
    }
}
