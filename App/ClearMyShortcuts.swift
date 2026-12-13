import AppIntents
import Foundation
import ClearMyiPhoneCore

public enum ShortcutRouteCommand: String, Sendable {
    case openSwipeDeclutter
    case openVideoOptimizer

    public static let pendingDefaultsKey = "ClearMyiPhone.PendingShortcutRoute"
    public static let notificationName = Notification.Name("ClearMyiPhone.ShortcutRouteRequested")
}

/// Apple Shortcuts / Action Button / Back Tap action: Check iPhone Storage Health 100% locally.
public struct CheckStorageHealthIntent: AppIntent {
    public static let title = LocalizedStringResource(
        "shortcut.check_storage.title",
        defaultValue: "Check iPhone Storage Health"
    )
    public static let description = IntentDescription(
        LocalizedStringResource(
            "shortcut.check_storage.description",
            defaultValue: "Reads available iPhone capacity, APFS purgeable system cache, and System Data health 100% locally on-device."
        )
    )
    public static let openAppWhenRun: Bool = false

    public init() {}

    public func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let activeLocale = await MainActor.run { AppLocalizer.shared.resolvedLocale }
        let snapshot = StorageHealthMonitor.currentSnapshot()
        let diagnosis = SystemDataExplainer.diagnose(snapshot: snapshot, locale: activeLocale)

        let freeStr = ByteFormatting.string(fromByteCount: snapshot.availableImportantBytes, locale: activeLocale)
        let usedStr = ByteFormatting.string(fromByteCount: snapshot.usedBytes, locale: activeLocale)
        let purgeStr = ByteFormatting.string(fromByteCount: snapshot.purgeableSystemBytes, locale: activeLocale)

        let summary = await MainActor.run {
            AppLocalizer.shared.f(
                .shortcutStorageHealthSummary,
                freeStr,
                snapshot.usedPercentageInt,
                usedStr,
                purgeStr,
                diagnosis.headline
            )
        }
        return .result(value: summary, dialog: IntentDialog(stringLiteral: summary))
    }
}

/// Apple Shortcuts / Action Button / Back Tap action: Open Swipe Declutter fast photo card deck.
public struct OpenSwipeDeclutterIntent: AppIntent {
    public static let title = LocalizedStringResource(
        "shortcut.open_swipe.title",
        defaultValue: "Open Swipe Declutter"
    )
    public static let description = IntentDescription(
        LocalizedStringResource(
            "shortcut.open_swipe.description",
            defaultValue: "Opens ClearMyiPhone directly into the fast left/right Swipe Declutter photo deck."
        )
    )
    public static let openAppWhenRun: Bool = true

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult {
        UserDefaults.standard.set(ShortcutRouteCommand.openSwipeDeclutter.rawValue, forKey: ShortcutRouteCommand.pendingDefaultsKey)
        NotificationCenter.default.post(name: ShortcutRouteCommand.notificationName, object: ShortcutRouteCommand.openSwipeDeclutter.rawValue)
        return .result()
    }
}

/// Apple Shortcuts / Action Button / Back Tap action: Find Large Videos to Compress via hardware HEVC.
public struct FindLargeVideosIntent: AppIntent {
    public static let title = LocalizedStringResource(
        "shortcut.find_videos.title",
        defaultValue: "Find Large Videos to Compress"
    )
    public static let description = IntentDescription(
        LocalizedStringResource(
            "shortcut.find_videos.description",
            defaultValue: "Opens ClearMyiPhone directly into the hardware HEVC Video Compressor & Live Photo optimizer."
        )
    )
    public static let openAppWhenRun: Bool = true

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult {
        UserDefaults.standard.set(ShortcutRouteCommand.openVideoOptimizer.rawValue, forKey: ShortcutRouteCommand.pendingDefaultsKey)
        NotificationCenter.default.post(name: ShortcutRouteCommand.notificationName, object: ShortcutRouteCommand.openVideoOptimizer.rawValue)
        return .result()
    }
}

/// Registers ClearMyiPhone actions with the iOS Shortcuts app, Action Button, and Back Tap.
public struct ClearMyShortcutsProvider: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CheckStorageHealthIntent(),
            phrases: [
                "Check storage health in \(.applicationName)",
                "Check free space with \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource(
                "shortcut.check_storage.short_title",
                defaultValue: "Storage Health"
            ),
            systemImageName: "internaldrive.fill"
        )
        AppShortcut(
            intent: OpenSwipeDeclutterIntent(),
            phrases: [
                "Open Swipe Declutter in \(.applicationName)",
                "Declutter photos with \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource(
                "shortcut.open_swipe.short_title",
                defaultValue: "Swipe Declutter"
            ),
            systemImageName: "hand.draw.fill"
        )
        AppShortcut(
            intent: FindLargeVideosIntent(),
            phrases: [
                "Compress large videos in \(.applicationName)",
                "Find large videos with \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource(
                "shortcut.find_videos.short_title",
                defaultValue: "Compress Videos"
            ),
            systemImageName: "film.circle.fill"
        )
    }
}
