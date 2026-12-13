import SwiftUI
import UIKit
import ClearMyiPhoneCore

@main
struct ClearMyiPhoneApp: App {
    @State private var viewModel = AppViewModel()
    @StateObject private var localizer = AppLocalizer.shared

    init() {
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithTransparentBackground()
        tabAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        tabAppearance.backgroundColor = UIColor(red: 9.0 / 255.0, green: 10.0 / 255.0, blue: 20.0 / 255.0, alpha: 0.84)
        tabAppearance.shadowColor = UIColor.white.withAlphaComponent(0.10)

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(viewModel: viewModel)
                .environmentObject(localizer)
                .environment(\.locale, Locale(identifier: localizer.resolvedLocale.rawValue))
                .preferredColorScheme(.dark)
                .onChange(of: localizer.resolvedLocale) { _, newLocale in
                    viewModel.refreshForLocale(newLocale)
                }
        }
    }
}
