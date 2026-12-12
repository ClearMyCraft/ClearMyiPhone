import SwiftUI
import ClearMyiPhoneCore

struct SimilarTabView: View {
    @Bindable var viewModel: AppViewModel

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .similar)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    TopHeaderBar(
                        subtitle: "64-Bit Perceptual dHash & Sharpness Ranking",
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
        let totalBurstBytes = viewModel.report.reclaimableBytes(for: .similarBursts)
        return GlassBentoCard(cornerRadius: 22, padding: 17, tint: AppTab.similar.primaryAurora) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles.tv.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(AppTab.similar.secondaryAurora)
                        Text("PERCEPTUAL CLUSTERS")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.9)
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }

                    Text(ByteFormatting.string(fromByteCount: totalBurstBytes))
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(AppTab.similar.heroMetricGradient)

                    Text("\(viewModel.report.clusters.count) burst groups · Best Shot always kept untouched")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.84))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Label("Best Kept", systemImage: "crown.fill")
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(0.18)))
                        .overlay(Capsule().strokeBorder(AuroraPalette.keeperEmerald.opacity(0.45), lineWidth: 0.8))
                        .foregroundStyle(AuroraPalette.keeperEmerald)

                    Text("dHash <= 10 bits")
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
                Text("No Redundant Bursts Detected")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Text(viewModel.hasCompletedInitialScan
                     ? "Every photo in your library has a distinct perceptual signature."
                     : "Run a Smart Scan or load the Demo Library to inspect side-by-side Best Shot comparisons.")
                    .font(.system(size: 13))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .multilineTextAlignment(.center)

                if !viewModel.hasCompletedInitialScan {
                    Button("Try Demo Library") {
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
        GlassBentoCard(cornerRadius: 20, padding: 14) {
            VStack(alignment: .leading, spacing: 11) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(cluster.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(cluster.capturedWindowDescription)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }
                    Spacer()
                    Text("Save \(cluster.formattedReclaimable)")
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(AppTab.similar.secondaryAurora.opacity(0.16)))
                        .foregroundStyle(AppTab.similar.secondaryAurora)
                }

                // Side-by-side comparison strip: Best Shot (Kept) on left + Redundant duplicates on right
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
        VStack(alignment: .leading, spacing: 7) {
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
                    Text("Best Shot · Kept")
                        .font(.system(size: 10, weight: .bold))
                }
                .padding(.horizontal, 7)
                .padding(.vertical, 3.5)
                .background(Capsule().fill(Color.black.opacity(0.72)))
                .overlay(Capsule().strokeBorder(AuroraPalette.keeperEmerald.opacity(0.7), lineWidth: 0.8))
                .foregroundStyle(AuroraPalette.keeperEmerald)
                .padding(7)
            }

            HStack {
                Text("Sharp \(Int(best.sharpnessScore))")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AuroraPalette.keeperEmerald)
                Spacer()
                Text(best.megapixelsString)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AuroraPalette.textSecondary)
            }
            .frame(width: 148)
        }
    }

    private func redundantCopyCard(_ copy: MediaCandidate, similarityPercent: Int) -> some View {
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
                        Text("\(similarityPercent)% Match")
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
                    }

                    Spacer()

                    HStack {
                        Text(copy.formattedSize)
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
                        .accessibilityLabel("Protect Photo")
                    }
                }
                .padding(7)
            }
            .frame(width: 136, height: 116)

            HStack {
                Text("Sharp \(Int(copy.sharpnessScore))")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(AuroraPalette.textSecondary)
                Spacer()
                Text(isSelected ? "Remove" : "Keep")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(isSelected ? AppTab.similar.secondaryAurora : AuroraPalette.textMuted)
            }
            .frame(width: 136)
        }
    }

    private var similarCleanupBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(selectedClusterCopiesCount) redundant burst copies")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AuroraPalette.textSecondary)
                Text("Reclaim \(ByteFormatting.string(fromByteCount: selectedClusterBytes))")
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
                    Text("Clean Copies")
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
