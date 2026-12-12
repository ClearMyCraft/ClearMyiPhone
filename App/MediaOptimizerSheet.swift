import SwiftUI
import ClearMyiPhoneCore

struct MediaOptimizerSheet: View {
    @Bindable var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var mode: OptimizerMode = .videoCompressor

    enum OptimizerMode: String, CaseIterable, Identifiable {
        case videoCompressor = "HEVC Video Compressor"
        case liveToStill = "Live Photo → Still"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackgroundView(tab: .declutter)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 15) {
                        modePicker
                        summaryHeroCard
                        optionsCard

                        if viewModel.isOptimizingMedia {
                            progressBanner
                        }

                        if mode == .videoCompressor {
                            videoListSection
                        } else {
                            livePhotoBatchSection
                        }

                        if !viewModel.completedOptimizations.isEmpty {
                            completedHistorySection
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Media Optimizer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var modePicker: some View {
        HStack(spacing: 8) {
            ForEach(OptimizerMode.allCases) { item in
                let active = mode == item
                Button {
                    mode = item
                } label: {
                    Text(item.rawValue)
                        .font(.system(size: 13, weight: active ? .semibold : .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(active ? AnyShapeStyle(AppTab.declutter.accentGradient) : AnyShapeStyle(Color.white.opacity(0.07)))
                        )
                        .foregroundStyle(.white.opacity(active ? 1.0 : 0.78))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var summaryHeroCard: some View {
        let estBytes = mode == .videoCompressor
            ? MediaOptimizerEngine.totalEstimatedVideoSavings(
                videos: viewModel.report.largeVideos,
                preset: viewModel.selectedCompressionPreset
            )
            : MediaOptimizerEngine.totalEstimatedLivePhotoSavings(
                livePhotos: viewModel.report.livePhotos
            )

        return GlassBentoCard(cornerRadius: 20, padding: 16, tint: Color(red: 0.98, green: 0.56, blue: 0.24)) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(
                        mode == .videoCompressor ? "HARDWARE HEVC ENCODER" : "FULL-RES STILL EXTRACTOR",
                        systemImage: mode == .videoCompressor ? "cpu.fill" : "livephoto.slash"
                    )
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(Color(red: 0.98, green: 0.66, blue: 0.28))

                    Spacer()

                    Text("Preserves Date & GPS")
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(0.18)))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                }

                Text("Save ~\(ByteFormatting.string(fromByteCount: estBytes))")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)

                Text(mode == .videoCompressor
                     ? "Re-encodes heavy 4K60/ProRes clips locally on Apple Silicon without uploading a single frame."
                     : "Extracts the crisp full-resolution still photo via PHAssetResourceManager and queues heavy motion loops for Recently Deleted.")
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)
            }
        }
    }

    private var optionsCard: some View {
        GlassBentoCard(cornerRadius: 18, padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                if mode == .videoCompressor {
                    Text("HEVC Compression Preset")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)

                    ForEach(VideoCompressionPreset.allCases) { preset in
                        let selected = viewModel.selectedCompressionPreset == preset
                        Button {
                            viewModel.selectedCompressionPreset = preset
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(selected ? AppTab.declutter.secondaryAurora : Color.white.opacity(0.35))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(preset.title)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(.white)
                                    Text(preset.subtitle)
                                        .font(.system(size: 11))
                                        .foregroundStyle(AuroraPalette.textSecondary)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    Divider().overlay(Color.white.opacity(0.10))
                }

                Toggle(isOn: $viewModel.stageOriginalsForTrashAfterOptimize) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Move Oversized Originals to Recently Deleted")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("Originals stay recoverable for 30 days in iOS Recently Deleted.")
                            .font(.system(size: 11))
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }
                }
                .tint(AuroraPalette.keeperEmerald)
            }
        }
    }

    private var progressBanner: some View {
        GlassBentoCard(cornerRadius: 15, padding: 12) {
            HStack(spacing: 10) {
                ProgressView()
                    .tint(.white)
                Text(viewModel.optimizerProgressText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
            }
        }
    }

    private var videoListSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Oversized Videos (\(viewModel.report.largeVideos.count))")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)

            if viewModel.report.largeVideos.isEmpty {
                GlassBentoCard(cornerRadius: 16, padding: 16) {
                    Text("No oversized videos pending compression.")
                        .font(.system(size: 13))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            } else {
                ForEach(viewModel.report.largeVideos) { video in
                    let est = MediaOptimizerEngine.estimateVideoCompression(
                        for: video,
                        preset: viewModel.selectedCompressionPreset
                    )
                    GlassBentoCard(cornerRadius: 17, padding: 12) {
                        HStack(spacing: 12) {
                            MediaThumbnailView(candidate: video, cornerRadius: 11)
                                .frame(width: 68, height: 64)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(video.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)

                                HStack(spacing: 5) {
                                    Text(ByteFormatting.string(fromByteCount: est.beforeBytes))
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(AuroraPalette.textSecondary)
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                    Text("~\(ByteFormatting.string(fromByteCount: est.estimatedAfterBytes))")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                    Text("(-\(est.savingsPercent)%)")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                }
                            }

                            Spacer()

                            Button {
                                Task { await viewModel.compressVideoCandidate(video) }
                            } label: {
                                Text("Compress")
                                    .font(.system(size: 12, weight: .semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(AppTab.declutter.accentGradient))
                                    .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.isOptimizingMedia)
                        }
                    }
                }
            }
        }
    }

    private var livePhotoBatchSection: some View {
        let lives = viewModel.report.livePhotos
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Heavy Live Photos (\(lives.count))")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                if !lives.isEmpty {
                    Button {
                        Task { await viewModel.batchConvertLivePhotosToStills(lives) }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "sparkles")
                            Text("Convert All (\(lives.count))")
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(AppTab.declutter.accentGradient))
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isOptimizingMedia)
                }
            }

            if lives.isEmpty {
                GlassBentoCard(cornerRadius: 16, padding: 16) {
                    Text("No heavy Live Photos remaining.")
                        .font(.system(size: 13))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            } else {
                ForEach(lives) { item in
                    let est = MediaOptimizerEngine.estimateLivePhotoStillConversion(for: item)
                    GlassBentoCard(cornerRadius: 16, padding: 12) {
                        HStack(spacing: 12) {
                            MediaThumbnailView(candidate: item, cornerRadius: 10)
                                .frame(width: 60, height: 58)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text("\(ByteFormatting.string(fromByteCount: est.beforeBytes)) → ~\(ByteFormatting.string(fromByteCount: est.estimatedAfterBytes)) crisp still (Save \(est.savingsPercent)%)")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(AuroraPalette.keeperEmerald)
                            }

                            Spacer()

                            Button {
                                Task { await viewModel.batchConvertLivePhotosToStills([item]) }
                            } label: {
                                Text("Extract")
                                    .font(.system(size: 12, weight: .semibold))
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(Color.white.opacity(0.11)))
                                    .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.isOptimizingMedia)
                        }
                    }
                }
            }
        }
    }

    private var completedHistorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Completed Optimizations")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)

            ForEach(viewModel.completedOptimizations.prefix(5)) { done in
                GlassBentoCard(cornerRadius: 14, padding: 11) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(done.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text("\(ByteFormatting.string(fromByteCount: done.beforeBytes)) → \(ByteFormatting.string(fromByteCount: done.afterBytes))")
                                .font(.system(size: 11))
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }
                        Spacer()
                        Text("Saved \(ByteFormatting.string(fromByteCount: done.savedBytes))")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                    }
                }
            }
        }
    }
}
