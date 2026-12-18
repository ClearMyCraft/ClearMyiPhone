import SwiftUI
import ClearMyiPhoneCore

struct SimilarTabView: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .similar)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    TopHeaderBar(
                        subtitle: AppTab.similar.localizedHeaderSubtitle(in: localizer.resolvedLocale),
                        isDemoMode: viewModel.isDemoMode,
                        protectedCount: viewModel.protectedEntries.count,
                        onOpenVault: { viewModel.isVaultSheetPresented = true }
                    )

                    similarHeroSummary

                    if viewModel.report.clusters.isEmpty {
                        emptyClustersCard
                    } else {
                        ForEach(viewModel.report.clusters) { cluster in
                            clusterComparisonCard(cluster)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 18)
            }
            .safeAreaInset(edge: .bottom) {
                if selectedClusterCopiesCount > 0 {
                    similarCleanupBar
                }
            }
        }
    }

    private var clusterCopyIDs: Set<String> {
        Set(viewModel.report.clusters.flatMap { $0.redundantCopies.map(\.id) })
    }

    private var selectedClusterCopiesCount: Int {
        viewModel.selectedMediaIDs.intersection(clusterCopyIDs).count
    }

    private var selectedClusterBytes: Int64 {
        let lookup = viewModel.report.allFlaggedCandidatesByID
        return viewModel.selectedMediaIDs.intersection(clusterCopyIDs).reduce(Int64(0)) { sum, id in
            sum + (lookup[id]?.byteSize ?? 0)
        }
    }

    private var similarHeroSummary: some View {
        let loc = localizer.resolvedLocale
        let totalBurstBytes = viewModel.report.reclaimableBytes(for: .similarBursts)
        return GlassBentoCard(cornerRadius: 22, padding: 17, tint: AppTab.similar.primaryAurora) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles.tv.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(AppTab.similar.secondaryAurora)
                        Text(localizer.t(.perceptualClustersEyebrow))
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.9)
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }

                    Text(ByteFormatting.string(fromByteCount: totalBurstBytes, locale: loc))
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(AppTab.similar.heroMetricGradient)

                    Text(localizer.f(.burstGroupsCountSummary, viewModel.report.clusters.count))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.84))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Label(localizer.t(.bestKeptBadge), systemImage: "crown.fill")
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(0.18)))
                        .overlay(Capsule().strokeBorder(AuroraPalette.keeperEmerald.opacity(0.45), lineWidth: 0.8))
                        .foregroundStyle(AuroraPalette.keeperEmerald)

                    Text(localizer.t(.dHashThresholdBadge))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(AuroraPalette.textMuted)
                }
            }
        }
    }

    private var emptyClustersCard: some View {
        GlassBentoCard(cornerRadius: 20, padding: 24) {
            VStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(AuroraPalette.keeperEmerald)
                Text(localizer.t(.noRedundantBurstsTitle))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Text(viewModel.hasCompletedInitialScan
                     ? localizer.t(.noRedundantBurstsScannedBody)
                     : localizer.t(.noRedundantBurstsInitialBody))
                    .font(.system(size: 13))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .multilineTextAlignment(.center)

                if !viewModel.hasCompletedInitialScan {
                    Button(localizer.t(.tryDemoLibraryButton)) {
                        viewModel.enableDemoMode()
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(AppTab.similar.accentGradient))
                    .foregroundStyle(.white)
                    .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func clusterComparisonCard(_ cluster: SimilarityCluster) -> some View {
        let loc = localizer.resolvedLocale
        return GlassBentoCard(cornerRadius: 20, padding: 14) {
            VStack(alignment: .leading, spacing: 11) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(cluster.localizedTitle(in: loc))
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(cluster.localizedCapturedWindowDescription(in: loc))
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }
                    Spacer()
                    Text(localizer.f(.reclaimAmountLine, cluster.localizedFormattedReclaimable(in: loc)))
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(AppTab.similar.secondaryAurora.opacity(0.16)))
                        .foregroundStyle(AppTab.similar.secondaryAurora)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        bestShotCard(cluster.bestShot)

                        ForEach(cluster.redundantCopies) { copy in
                            redundantCopyCard(
                                copy,
                                similarityPercent: cluster.similarityPercent(for: copy.id)
                            )
                        }
                    }
                }
            }
        }
    }

    private func bestShotCard(_ best: MediaCandidate) -> some View {
        let loc = localizer.resolvedLocale
        return VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .topLeading) {
                MediaThumbnailView(candidate: best, cornerRadius: 13)
                    .frame(width: 148, height: 116)
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .strokeBorder(AuroraPalette.keeperEmerald.opacity(0.75), lineWidth: 1.5)
                    )

                HStack(spacing: 4) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 9, weight: .bold))
                    Text(localizer.t(.bestShotKeptBadge))
                        .font(.system(size: 10, weight: .bold))
                        .lineLimit(1)
                }
                .padding(.horizontal, 7)
                .padding(.vertical, 3.5)
                .background(Capsule().fill(Color.black.opacity(0.72)))
                .overlay(Capsule().strokeBorder(AuroraPalette.keeperEmerald.opacity(0.7), lineWidth: 0.8))
                .foregroundStyle(AuroraPalette.keeperEmerald)
                .padding(7)
            }

            HStack {
                Text(localizer.f(.sharpnessScoreBadge, Int(best.sharpnessScore)))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AuroraPalette.keeperEmerald)
                Spacer()
                Text(best.localizedMegapixelsString(in: loc))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AuroraPalette.textSecondary)
            }
            .frame(width: 148)
        }
    }

    private func redundantCopyCard(_ copy: MediaCandidate, similarityPercent: Int) -> some View {
        let loc = localizer.resolvedLocale
        let isSelected = viewModel.selectedMediaIDs.contains(copy.id)
        return VStack(alignment: .leading, spacing: 7) {
            ZStack {
                MediaThumbnailView(candidate: copy, cornerRadius: 13)
                    .frame(width: 136, height: 116)
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .strokeBorder(
                                isSelected ? AppTab.similar.secondaryAurora.opacity(0.85) : Color.white.opacity(0.14),
                                lineWidth: isSelected ? 1.5 : 0.7
                            )
                    )

                VStack {
                    HStack {
                        Text(localizer.f(.percentValue, similarityPercent))
                            .font(.system(size: 9, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.black.opacity(0.68)))
                            .foregroundStyle(.white.opacity(0.92))

                        Spacer()

                        Button {
                            viewModel.toggleMediaSelection(copy.id)
                        } label: {
                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 19, weight: .bold))
                                .foregroundStyle(isSelected ? AppTab.similar.secondaryAurora : .white.opacity(0.75))
                                .background(Circle().fill(Color.black.opacity(0.45)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(verbatim: copy.title))
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }

                    Spacer()

                    HStack {
                        Text(copy.localizedFormattedSize(in: loc))
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2.5)
                            .background(Capsule().fill(Color.black.opacity(0.65)))
                            .foregroundStyle(.white)

                        Spacer()

                        Button {
                            viewModel.protectMedia(copy)
                        } label: {
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 11, weight: .semibold))
                                .padding(5)
                                .background(Circle().fill(Color.black.opacity(0.65)))
                                .foregroundStyle(AuroraPalette.keeperEmerald)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(localizer.t(.protectButton))
                    }
                }
                .padding(7)
            }
            .frame(width: 136, height: 116)

            HStack {
                Text(localizer.f(.sharpnessScoreBadge, Int(copy.sharpnessScore)))
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(AuroraPalette.textSecondary)
                Spacer()
                Text(isSelected ? localizer.t(.removeButton) : localizer.t(.keepLabel))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(isSelected ? AppTab.similar.secondaryAurora : AuroraPalette.textMuted)
            }
            .frame(width: 136)
        }
    }

    private var similarCleanupBar: some View {
        let loc = localizer.resolvedLocale
        let reclaimStr = ByteFormatting.string(fromByteCount: selectedClusterBytes, locale: loc)
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(localizer.f(.selectedCountSummary, selectedClusterCopiesCount))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AuroraPalette.textSecondary)
                Text(localizer.f(.reclaimAmountLine, reclaimStr))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }

            Spacer()

            Button {
                Task { await viewModel.moveSelectedMediaToRecentlyDeleted() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "trash")
                        .font(.system(size: 13, weight: .bold))
                    Text(localizer.t(.cleanCopiesButton))
                        .font(.system(size: 14, weight: .semibold))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
                .background(Capsule().fill(AppTab.similar.accentGradient))
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.20), lineWidth: 0.9)
                )
        )
        .shadow(color: .black.opacity(0.45), radius: 16, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }
}
