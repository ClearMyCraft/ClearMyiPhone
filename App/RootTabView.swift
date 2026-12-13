import SwiftUI
import ClearMyiPhoneCore

struct RootTabView: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $viewModel.selectedTab) {
                DeclutterTabView(viewModel: viewModel)
                    .tabItem {
                        Label(
                            AppTab.declutter.localizedTitle(in: localizer.resolvedLocale),
                            systemImage: AppTab.declutter.symbolName
                        )
                    }
                    .tag(AppTab.declutter)

                SimilarTabView(viewModel: viewModel)
                    .tabItem {
                        Label(
                            AppTab.similar.localizedTitle(in: localizer.resolvedLocale),
                            systemImage: AppTab.similar.symbolName
                        )
                    }
                    .tag(AppTab.similar)

                FilesTabView(viewModel: viewModel)
                    .tabItem {
                        Label(
                            AppTab.files.localizedTitle(in: localizer.resolvedLocale),
                            systemImage: AppTab.files.symbolName
                        )
                    }
                    .tag(AppTab.files)

                ShieldTabView(viewModel: viewModel)
                    .tabItem {
                        Label(
                            AppTab.shield.localizedTitle(in: localizer.resolvedLocale),
                            systemImage: AppTab.shield.symbolName
                        )
                    }
                    .tag(AppTab.shield)

                HealthTabView(viewModel: viewModel)
                    .tabItem {
                        Label(
                            AppTab.health.localizedTitle(in: localizer.resolvedLocale),
                            systemImage: AppTab.health.symbolName
                        )
                    }
                    .tag(AppTab.health)
            }
            .tint(viewModel.selectedTab.secondaryAurora)

            if let toast = viewModel.toastMessage {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                    Text(toast)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.20), lineWidth: 0.8))
                )
                .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
                .padding(.horizontal, 18)
                .padding(.bottom, 74)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: viewModel.toastMessage)
        .sheet(item: $viewModel.activeCategoryDetail) { category in
            CategoryDetailSheet(viewModel: viewModel, category: category)
                .environmentObject(localizer)
                .environment(\.locale, Locale(identifier: localizer.resolvedLocale.rawValue))
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $viewModel.isSwipeSheetPresented) {
            SwipeDeclutterView(viewModel: viewModel)
                .environmentObject(localizer)
                .environment(\.locale, Locale(identifier: localizer.resolvedLocale.rawValue))
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $viewModel.isOptimizerSheetPresented) {
            MediaOptimizerSheet(viewModel: viewModel)
                .environmentObject(localizer)
                .environment(\.locale, Locale(identifier: localizer.resolvedLocale.rawValue))
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $viewModel.isHistorySheetPresented) {
            CleanupHistorySheet(viewModel: viewModel)
                .environmentObject(localizer)
                .environment(\.locale, Locale(identifier: localizer.resolvedLocale.rawValue))
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $viewModel.isVaultSheetPresented) {
            ProtectedVaultSheet(viewModel: viewModel)
                .environmentObject(localizer)
                .environment(\.locale, Locale(identifier: localizer.resolvedLocale.rawValue))
                .preferredColorScheme(.dark)
        }
        .onReceive(NotificationCenter.default.publisher(for: ShortcutRouteCommand.notificationName)) { note in
            viewModel.consumePendingShortcutRoute(note.object as? String)
        }
    }
}
