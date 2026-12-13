import SwiftUI
import ClearMyiPhoneCore

struct ProtectedVaultSheet: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackgroundView(tab: .declutter)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        demoToggleCard
                        privacyGuaranteeCard
                        protectedEntriesSection
                    }
                    .padding(18)
                }
            }
            .navigationTitle(localizer.t(.protectedVaultSheetTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(localizer.t(.doneButton)) { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var demoToggleCard: some View {
        GlassBentoCard(cornerRadius: 18, padding: 15) {
            Toggle(isOn: Binding(
                get: { viewModel.isDemoMode },
                set: { enabled in
                    if enabled {
                        viewModel.enableDemoMode()
                    } else {
                        viewModel.disableDemoMode()
                    }
                }
            )) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(localizer.t(.syntheticDemoLibraryTitle))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(localizer.t(.syntheticDemoLibraryBody))
                        .font(.system(size: 12))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            }
            .tint(AppTab.declutter.primaryAurora)
        }
    }

    private var privacyGuaranteeCard: some View {
        GlassBentoCard(cornerRadius: 18, padding: 15) {
            HStack(alignment: .top, spacing: 11) {
                Image(systemName: "hand.raised.shield.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(AuroraPalette.keeperEmerald)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localizer.t(.zeroNetworkTitle))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(localizer.t(.zeroNetworkBody))
                        .font(.system(size: 12))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            }
        }
    }

    private var protectedEntriesSection: some View {
        let loc = localizer.resolvedLocale
        return VStack(alignment: .leading, spacing: 10) {
            Text(localizer.f(.buttonWithCount, localizer.t(.protectedExclusionsHeader), viewModel.protectedEntries.count))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)

            if viewModel.protectedEntries.isEmpty {
                GlassBentoCard(cornerRadius: 16, padding: 16) {
                    Text(localizer.t(.protectedExclusionsEmptyBody))
                        .font(.system(size: 12))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            } else {
                ForEach(viewModel.protectedEntries) { entry in
                    GlassBentoCard(cornerRadius: 15, padding: 12) {
                        HStack {
                            Image(systemName: entry.kind == .photoAsset ? "photo.badge.checkmark.fill" : "doc.badge.gearshape.fill")
                                .foregroundStyle(AuroraPalette.keeperEmerald)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(DemoLocalization.localizedMediaTitle(id: entry.id, locale: loc) ?? entry.label)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text(entry.subtitle)
                                    .font(.system(size: 11))
                                    .foregroundStyle(AuroraPalette.textSecondary)
                            }
                            Spacer()
                            Button(localizer.t(.removeButton)) {
                                viewModel.unprotect(id: entry.id)
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.red.opacity(0.9))
                        }
                    }
                }
            }
        }
    }
}
