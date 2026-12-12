import SwiftUI
import ClearMyiPhoneCore

struct CleanupHistorySheet: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @Environment(\.dismiss) private var dismiss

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
        GlassBentoCard(cornerRadius: 22, padding: 17, tint: AppTab.health.primaryAurora) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("LOCAL CLEANUP LEDGER", systemImage: "clock.arrow.circlepath")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.85)
                        .foregroundStyle(AppTab.health.secondaryAurora)
                    Spacer()
                    Text("\(viewModel.cleanupEntries.count) batches")
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.white.opacity(0.10)))
                        .foregroundStyle(.white.opacity(0.88))
                }

                Text(ByteFormatting.string(fromByteCount: viewModel.lifetimeReclaimedBytes))
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(AppTab.health.heroMetricGradient)

                Text("reclaimed across local cleanups · Photos stay in iOS Recently Deleted for 30 days and Downloads are quarantined for 1-tap restore.")
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)

                if let logURL = viewModel.cleanupLogShareURL {
                    ShareLink(item: logURL) {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.text.fill")
                            Text("Export Plain-Text Cleanup Log (.txt)")
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(AppTab.health.accentGradient))
                        .foregroundStyle(.white)
                        .padding(.top, 2)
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
                Text("No Cleanups Recorded Yet")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text("Every photo batch, HEVC compression, or Downloads cleanup you run is logged locally here with recovery status.")
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func historyRowCard(_ entry: CleanupHistoryEntry) -> some View {
        GlassBentoCard(cornerRadius: 18, padding: 14) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .center) {
                    Image(systemName: entry.kind.symbolName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTab.health.primaryAurora)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.kind.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(entry.timestamp.formatted(date: .abbreviated, time: .shortened))
                            .font(.system(size: 11))
                            .foregroundStyle(AuroraPalette.textMuted)
                    }

                    Spacer()

                    Text("+\(ByteFormatting.string(fromByteCount: entry.bytesFreed))")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                }

                VStack(alignment: .leading, spacing: 3) {
                    ForEach(entry.itemTitles.prefix(3), id: \.self) { title in
                        Text("• \(title)")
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
                        Text(entry.recoveryStatus.badgeLabel())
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
