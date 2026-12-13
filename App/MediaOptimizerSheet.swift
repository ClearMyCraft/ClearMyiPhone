import SwiftUI
import UniformTypeIdentifiers
import ClearMyiPhoneCore

struct MediaOptimizerSheet: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @Environment(\.dismiss) private var dismiss
    @State private var mode: OptimizerMode = .videoCompressor
    @State private var isImageFileImporterPresented = false

    enum OptimizerMode: String, CaseIterable, Identifiable {
        case videoCompressor
        case photoSqueezer
        case liveToStill

        var id: String { rawValue }

        func localizedTitle(in locale: AppLocale) -> String {
            switch self {
            case .videoCompressor: return AppLocalizer.string(.modeVideoCompressor, locale: locale)
            case .photoSqueezer: return AppLocalizer.string(.modePhotoSqueezer, locale: locale)
            case .liveToStill: return AppLocalizer.string(.modeLiveToStill, locale: locale)
            }
        }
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

                        switch mode {
                        case .videoCompressor:
                            videoListSection
                        case .photoSqueezer:
                            photoSqueezerSection
                        case .liveToStill:
                            livePhotoBatchSection
                        }

                        if !viewModel.completedOptimizations.isEmpty {
                            completedHistorySection
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle(localizer.t(.mediaOptimizerTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(localizer.t(.doneButton)) { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .fileImporter(
            isPresented: $isImageFileImporterPresented,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let first = urls.first {
                viewModel.squeezePickedImageFile(first)
            }
        }
    }

    private var modePicker: some View {
        let loc = localizer.resolvedLocale
        return HStack(spacing: 7) {
            ForEach(OptimizerMode.allCases) { item in
                let active = mode == item
                Button {
                    mode = item
                } label: {
                    Text(item.localizedTitle(in: loc))
                        .font(.system(size: 12.5, weight: active ? .semibold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .padding(.horizontal, 6)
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
        let loc = localizer.resolvedLocale
        let estBytes: Int64 = {
            switch mode {
            case .videoCompressor:
                return MediaOptimizerEngine.totalEstimatedVideoSavings(
                    videos: viewModel.report.largeVideos,
                    preset: viewModel.selectedCompressionPreset
                )
            case .photoSqueezer:
                let photoSave = ImageSqueezer.totalEstimatedPhotoSavings(
                    photos: viewModel.oversizedPhotoCandidates,
                    preset: viewModel.selectedPhotoSqueezePreset
                )
                let fileSave = ImageSqueezer.totalEstimatedImageFileSavings(
                    files: viewModel.fileItems,
                    preset: viewModel.selectedPhotoSqueezePreset
                )
                return photoSave + fileSave
            case .liveToStill:
                return MediaOptimizerEngine.totalEstimatedLivePhotoSavings(
                    livePhotos: viewModel.report.livePhotos
                )
            }
        }()

        let eyebrowText: String = {
            switch mode {
            case .videoCompressor: return localizer.t(.hevcEncoderEyebrow)
            case .photoSqueezer: return localizer.t(.photoSqueezerEyebrow)
            case .liveToStill: return localizer.t(.stillExtractorEyebrow)
            }
        }()

        let eyebrowIcon: String = {
            switch mode {
            case .videoCompressor: return "cpu.fill"
            case .photoSqueezer: return "photo.badge.arrow.down.fill"
            case .liveToStill: return "livephoto.slash"
            }
        }()

        let bodyText: String = {
            switch mode {
            case .videoCompressor: return localizer.t(.hevcHeroBody)
            case .photoSqueezer: return localizer.t(.photoSqueezerHeroBody)
            case .liveToStill: return localizer.t(.liveStillHeroBody)
            }
        }()

        let estStr = ByteFormatting.string(fromByteCount: estBytes, locale: loc)

        return GlassBentoCard(cornerRadius: 20, padding: 16, tint: Color(red: 0.98, green: 0.56, blue: 0.24)) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(eyebrowText, systemImage: eyebrowIcon)
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(Color(red: 0.98, green: 0.66, blue: 0.28))

                    Spacer()

                    Text(localizer.t(.preservesDateAndGPS))
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(0.18)))
                        .foregroundStyle(AuroraPalette.keeperEmerald)
                }

                Text(localizer.f(.approxValue, estStr))
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)

                Text(bodyText)
                    .font(.system(size: 12))
                    .foregroundStyle(AuroraPalette.textSecondary)
            }
        }
    }

    private var optionsCard: some View {
        let loc = localizer.resolvedLocale
        return GlassBentoCard(cornerRadius: 18, padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                if mode == .videoCompressor {
                    Text(localizer.t(.hevcPresetHeader))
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
                                    Text(preset.localizedTitle(in: loc))
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(.white)
                                    Text(preset.localizedSubtitle(in: loc))
                                        .font(.system(size: 11))
                                        .foregroundStyle(AuroraPalette.textSecondary)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    Divider().overlay(Color.white.opacity(0.10))
                } else if mode == .photoSqueezer {
                    Text(localizer.t(.photoSqueezePresetHeader))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)

                    ForEach(ImageSqueezePreset.allCases) { preset in
                        let selected = viewModel.selectedPhotoSqueezePreset == preset
                        Button {
                            viewModel.selectedPhotoSqueezePreset = preset
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(selected ? AppTab.declutter.secondaryAurora : Color.white.opacity(0.35))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(preset.localizedTitle(in: loc))
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(.white)
                                    Text(preset.localizedSubtitle(in: loc))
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
                        Text(localizer.t(.moveOriginalsToggleTitle))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(localizer.t(.moveOriginalsToggleBody))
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
        let loc = localizer.resolvedLocale
        return VStack(alignment: .leading, spacing: 10) {
            Text(localizer.f(.buttonWithCount, localizer.t(.oversizedVideosHeader), viewModel.report.largeVideos.count))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)

            if viewModel.report.largeVideos.isEmpty {
                GlassBentoCard(cornerRadius: 16, padding: 16) {
                    Text(localizer.t(.noOversizedVideos))
                        .font(.system(size: 13))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            } else {
                ForEach(viewModel.report.largeVideos) { video in
                    let est = MediaOptimizerEngine.estimateVideoCompression(
                        for: video,
                        preset: viewModel.selectedCompressionPreset
                    )
                    let beforeStr = ByteFormatting.string(fromByteCount: est.beforeBytes, locale: loc)
                    let afterStr = ByteFormatting.string(fromByteCount: est.estimatedAfterBytes, locale: loc)

                    GlassBentoCard(cornerRadius: 17, padding: 12) {
                        HStack(spacing: 12) {
                            MediaThumbnailView(candidate: video, cornerRadius: 11)
                                .frame(width: 68, height: 64)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(video.localizedTitle(in: loc))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)

                                HStack(spacing: 5) {
                                    Text(beforeStr)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(AuroraPalette.textSecondary)
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                    Text(localizer.f(.approxValue, afterStr))
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                    Text(localizer.f(.negativePercentParen, est.savingsPercent))
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                }
                            }

                            Spacer()

                            Button {
                                Task { await viewModel.compressVideoCandidate(video) }
                            } label: {
                                Text(localizer.t(.compressButton))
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

    private var photoSqueezerSection: some View {
        let loc = localizer.resolvedLocale
        let photos = viewModel.oversizedPhotoCandidates
        let imageFiles = viewModel.oversizedImageFileItems

        return VStack(alignment: .leading, spacing: 14) {
            Button {
                isImageFileImporterPresented = true
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "folder.badge.gearshape")
                        .font(.system(size: 13, weight: .semibold))
                    Text(localizer.t(.squeezeImageFileButton))
                        .font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AuroraPalette.textMuted)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.8)
                )
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            if !imageFiles.isEmpty {
                VStack(alignment: .leading, spacing: 9) {
                    Text(localizer.f(.buttonWithCount, localizer.t(.oversizedImageFilesHeader), imageFiles.count))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)

                    ForEach(imageFiles) { fileItem in
                        let est = ImageSqueezer.estimateFileSqueeze(
                            for: fileItem,
                            preset: viewModel.selectedPhotoSqueezePreset
                        )
                        let beforeStr = ByteFormatting.string(fromByteCount: est.beforeBytes, locale: loc)
                        let afterStr = ByteFormatting.string(fromByteCount: est.estimatedAfterBytes, locale: loc)

                        GlassBentoCard(cornerRadius: 16, padding: 12) {
                            HStack(spacing: 11) {
                                Image(systemName: "doc.richtext.fill")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(AppTab.files.secondaryAurora)
                                    .frame(width: 38, height: 38)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(AppTab.files.primaryAurora.opacity(0.18))
                                    )

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(fileItem.fileName)
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text(localizer.f(.beforeToApproxAfterPercentLine, beforeStr, afterStr, est.savingsPercent))
                                        .font(.system(size: 11.5, weight: .semibold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                }

                                Spacer()

                                Button {
                                    viewModel.squeezeFileClutterImage(fileItem)
                                } label: {
                                    Text(localizer.t(.squeezeButton))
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
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(localizer.f(.buttonWithCount, localizer.t(.oversizedPhotosHeader), photos.count))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    if !photos.isEmpty {
                        Button {
                            Task { await viewModel.batchSqueezePhotos(photos) }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "sparkles")
                                Text(localizer.f(.buttonWithCount, localizer.t(.squeezeAllButton), photos.count))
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

                if photos.isEmpty {
                    GlassBentoCard(cornerRadius: 16, padding: 16) {
                        Text(localizer.t(.noOversizedPhotos))
                            .font(.system(size: 13))
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }
                } else {
                    ForEach(photos) { photo in
                        let est = ImageSqueezer.estimatePhotoSqueeze(
                            for: photo,
                            preset: viewModel.selectedPhotoSqueezePreset
                        )
                        let beforeStr = ByteFormatting.string(fromByteCount: est.beforeBytes, locale: loc)
                        let afterStr = ByteFormatting.string(fromByteCount: est.estimatedAfterBytes, locale: loc)

                        GlassBentoCard(cornerRadius: 16, padding: 12) {
                            HStack(spacing: 12) {
                                MediaThumbnailView(candidate: photo, cornerRadius: 10)
                                    .frame(width: 60, height: 58)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(photo.localizedTitle(in: loc))
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text(
                                        localizer.f(
                                            .resolutionBeforeToApproxAfterPercentLine,
                                            photo.resolutionLabel,
                                            beforeStr,
                                            afterStr,
                                            est.savingsPercent
                                        )
                                    )
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(AuroraPalette.keeperEmerald)
                                }

                                Spacer()

                                Button {
                                    Task { await viewModel.squeezePhotoCandidate(photo) }
                                } label: {
                                    Text(localizer.t(.squeezeButton))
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
    }

    private var livePhotoBatchSection: some View {
        let loc = localizer.resolvedLocale
        let lives = viewModel.report.livePhotos
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(localizer.f(.buttonWithCount, localizer.t(.heavyLivePhotosHeader), lives.count))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                if !lives.isEmpty {
                    Button {
                        Task { await viewModel.batchConvertLivePhotosToStills(lives) }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "sparkles")
                            Text(localizer.f(.buttonWithCount, localizer.t(.convertAllButton), lives.count))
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
                    Text(localizer.t(.noHeavyLivePhotos))
                        .font(.system(size: 13))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            } else {
                ForEach(lives) { item in
                    let est = MediaOptimizerEngine.estimateLivePhotoStillConversion(for: item)
                    let beforeStr = ByteFormatting.string(fromByteCount: est.beforeBytes, locale: loc)
                    let afterStr = ByteFormatting.string(fromByteCount: est.estimatedAfterBytes, locale: loc)

                    GlassBentoCard(cornerRadius: 16, padding: 12) {
                        HStack(spacing: 12) {
                            MediaThumbnailView(candidate: item, cornerRadius: 10)
                                .frame(width: 60, height: 58)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.localizedTitle(in: loc))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text(localizer.f(.beforeToApproxAfterPercentLine, beforeStr, afterStr, est.savingsPercent))
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(AuroraPalette.keeperEmerald)
                            }

                            Spacer()

                            Button {
                                Task { await viewModel.batchConvertLivePhotosToStills([item]) }
                            } label: {
                                Text(localizer.t(.extractButton))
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
        let loc = localizer.resolvedLocale
        return VStack(alignment: .leading, spacing: 8) {
            Text(localizer.t(.completedOptimizationsHeader))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)

            ForEach(viewModel.completedOptimizations.prefix(5)) { done in
                let beforeStr = ByteFormatting.string(fromByteCount: done.beforeBytes, locale: loc)
                let afterStr = ByteFormatting.string(fromByteCount: done.afterBytes, locale: loc)
                let savedStr = ByteFormatting.string(fromByteCount: done.savedBytes, locale: loc)

                GlassBentoCard(cornerRadius: 14, padding: 11) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(DemoLocalization.localizedMediaTitle(id: done.id, locale: loc) ?? done.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text(localizer.f(.beforeToAfterLine, beforeStr, afterStr))
                                .font(.system(size: 11))
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }
                        Spacer()
                        Text(localizer.f(.negativeValue, savedStr))
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                    }
                }
            }
        }
    }
}
