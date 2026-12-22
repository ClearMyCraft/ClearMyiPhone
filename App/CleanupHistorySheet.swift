import SwiftUI
import ClearMyiPhoneCore

struct CleanupHistorySheet: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @Environment(\.dismiss) private var dismiss
    @State private var isConfirmingEmptyQuarantine = false

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackgroundView(tab: .health)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 15) {
                        summaryHeroCard

                        if viewModel.cleanupEntries.isEmpty {
                            emptyHistoryCard
                        } else {
                            ForEach(viewModel.cleanupEntries) { entry in
                                historyRowCard(entry)
                            }
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle(localizer.t(.cleanupHistorySheetTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if let logURL = viewModel.cleanupLogShareURL {
                        ShareLink(item: logURL) {
                            HStack(spacing: 4) {
                                Image(systemName: "square.and.arrow.up")
                                Text(localizer.t(.exportTxtButton))
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(AppTab.health.secondaryAurora)
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(localizer.t(.doneButton)) { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                viewModel.refreshCleanupLogExportFile()
            }
        }
    }

    private var summaryHeroCard: some View {
        let loc = localizer.resolvedLocale
        return GlassBentoCard(cornerRadius: 22, padding: 17, tint: AppTab.health.primaryAurora) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label(localizer.t(.cleanupLedgerEyebrow), systemImage: "clock.arrow.circlepath")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.85)
                        .foregroundStyle(AppTab.health.secondaryAurora)
                    Spacer()
                    Text(localizer.f(.cleanupBatchesBadge, viewModel.cleanupEntries.count))
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.white.opacity(0.10)))
                        .foregroundStyle(.white.opacity(0.88))
                }

                Text(ByteFormatting.string(fromByteCount: viewModel.lifetimeReclaimedBytes, locale: loc))
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(AppTab.health.heroMetricGradient)

                Text(localizer.t(.cleanupLedgerHeroBody))
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)

                if let logURL = viewModel.cleanupLogShareURL {
                    ShareLink(item: logURL) {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.text.fill")
                            Text(localizer.t(.exportPlainTextLogButton))
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(AppTab.health.accentGradient))
                        .foregroundStyle(.white)
                        .padding(.top, 2)
                    }
                }

                if viewModel.quarantinedBytes > 0 {
                    let heldText = ByteFormatting.string(fromByteCount: viewModel.quarantinedBytes, locale: loc)
                    Button {
                        isConfirmingEmptyQuarantine = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "trash.fill")
                            Text(localizer.f(.emptyQuarantineButton, heldText))
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.white.opacity(0.10)))
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .alert(localizer.t(.confirmEmptyQuarantineTitle), isPresented: $isConfirmingEmptyQuarantine) {
                        Button(localizer.t(.cancelButton), role: .cancel) {}
                        Button(localizer.f(.emptyQuarantineButton, heldText), role: .destructive) {
                            viewModel.emptyQuarantine()
                        }
                    } message: {
                        Text(localizer.f(.confirmEmptyQuarantineBody, heldText))
                    }
                }
            }
        }
    }

    private var emptyHistoryCard: some View {
        GlassBentoCard(cornerRadius: 18, padding: 22) {
            VStack(spacing: 8) {
                Image(systemName: "tray.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(AuroraPalette.textMuted)
                Text(localizer.t(.noCleanupsRecordedTitle))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(localizer.t(.noCleanupsRecordedBody))
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func historyRowCard(_ entry: CleanupHistoryEntry) -> some View {
        let loc = localizer.resolvedLocale
        let dateStyle = Date.FormatStyle(date: .abbreviated, time: .shortened).locale(loc.foundationLocale)
        let freedStr = ByteFormatting.string(fromByteCount: entry.bytesFreed, locale: loc)

        return GlassBentoCard(cornerRadius: 18, padding: 14) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .center) {
                    Image(systemName: entry.kind.symbolName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTab.health.primaryAurora)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.kind.localizedTitle(in: loc))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(entry.timestamp.formatted(dateStyle))
                            .font(.system(size: 11))
                            .foregroundStyle(AuroraPalette.textMuted)
                    }

                    Spacer()

                    Text(localizer.f(.positiveValue, freedStr))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                }

                VStack(alignment: .leading, spacing: 3) {
                    ForEach(entry.itemTitles.prefix(3), id: \.self) { title in
                        Text(localizer.f(.bulletItemLine, entry.localizedItemTitle(title, in: loc)))
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(AuroraPalette.textSecondary)
                            .lineLimit(1)
                    }
                }

                HStack {
                    HStack(spacing: 5) {
                        Image(systemName: "lifepreserver.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        Text(entry.recoveryStatus.localizedBadgeLabel(in: loc))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                    }

                    Spacer()

                    if entry.recoveryStatus.canRestoreInApp {
                        Button {
                            viewModel.restoreQuarantinedHistoryEntry(entry)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.uturn.backward")
                                Text(localizer.t(.restoreFilesButton))
                            }
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(0.22)))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
