import Foundation
import UserNotifications
import ClearMyiPhoneCore

/// Manages local Weekly / Monthly scan reminder notifications and Low-Storage threshold alerts.
/// Reminders only prompt the user to review storage — ClearMyiPhone never deletes anything unattended.
public final class ScanScheduleManager: @unchecked Sendable {
    public static let shared = ScanScheduleManager()

    private let cadenceKey = "ClearMyiPhone.ScanReminderCadence"
    private let thresholdKey = "ClearMyiPhone.LowStorageThreshold"
    private let scheduledReminderID = "clearmyiphone.scheduled.scan.reminder"
    private let lowStorageAlertID = "clearmyiphone.low.storage.alert"

    private init() {}

    public func savedCadence() -> ScanReminderCadence {
        guard let raw = UserDefaults.standard.string(forKey: cadenceKey),
              let parsed = ScanReminderCadence(rawValue: raw)
        else {
            return .off
        }
        return parsed
    }

    public func savedLowStorageThreshold() -> LowStorageAlertThreshold {
        guard let raw = UserDefaults.standard.string(forKey: thresholdKey),
              let parsed = LowStorageAlertThreshold(rawValue: raw)
        else {
            return .gb10
        }
        return parsed
    }

    public func requestNotificationPermissionIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    public func applyReminderCadence(_ cadence: ScanReminderCadence, isDemoMode: Bool = false) async -> Bool {
        // Trying the setting in the demo must not change the reminder the user really has.
        if isDemoMode { return true }
        UserDefaults.standard.set(cadence.rawValue, forKey: cadenceKey)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [scheduledReminderID])

        guard cadence != .off else { return true }

        let granted = await requestNotificationPermissionIfNeeded()
        guard granted else { return false }

        let activeLocale = AppLocalizer.currentSavedOrSystemLocale()
        let content = UNMutableNotificationContent()
        content.title = AppLocalizer.string(.scheduledNotificationTitle, locale: activeLocale)
        content.body = AppLocalizer.string(.scheduledNotificationBody, locale: activeLocale)
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = 10
        dateComponents.minute = 0
        switch cadence {
        case .weekly:
            dateComponents.weekday = 1 // Sunday 10:00 AM
        case .monthly:
            dateComponents.day = 1     // 1st of month 10:00 AM
        case .off:
            return true
        }

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: scheduledReminderID, content: content, trigger: trigger)
        try? await center.add(request)
        return true
    }

    public func saveLowStorageThreshold(_ threshold: LowStorageAlertThreshold) {
        UserDefaults.standard.set(threshold.rawValue, forKey: thresholdKey)
        if threshold == .off {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [lowStorageAlertID])
        }
    }

    /// Checks current free disk space against user's configured low-storage threshold and schedules a local alert if below threshold.
    @discardableResult
    public func evaluateAndNotifyIfLowStorage(
        snapshot: StorageSnapshot,
        threshold: LowStorageAlertThreshold,
        estimatedReclaimableBytes: Int64,
        isDemoMode: Bool = false
    ) async -> LowStorageAlertEvaluation {
        let activeLocale = AppLocalizer.currentSavedOrSystemLocale()
        let evaluation = ScanScheduleEvaluator.evaluateLowStorage(
            freeBytes: snapshot.availableImportantBytes,
            threshold: threshold,
            estimatedReclaimableBytes: estimatedReclaimableBytes,
            locale: activeLocale
        )

        guard evaluation.shouldAlert, !isDemoMode else {
            return evaluation
        }

        let granted = await requestNotificationPermissionIfNeeded()
        guard granted else { return evaluation }

        let content = UNMutableNotificationContent()
        content.title = evaluation.alertTitle
        content.body = evaluation.alertBody
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1.5, repeats: false)
        let req = UNNotificationRequest(identifier: lowStorageAlertID, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(req)
        return evaluation
    }
}
