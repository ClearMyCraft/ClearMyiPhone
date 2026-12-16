import SwiftUI
import UniformTypeIdentifiers
import ClearMyiPhoneCore

struct FilesTabView: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @State private var isFolderImporterPresented = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        let loc = localizer.resolvedLocale
        return ZStack {
            AuroraBackgroundView(tab: .files)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 15) {
                    TopHeaderBar(
                        subtitle: AppTab.files.localizedHeaderSubtitle(in: loc),
                        isDemoMode: viewModel.isDemoMode,
                        protectedCount: viewModel.protectedEntries.count,
                        onOpenHistory: { viewModel.isHistorySheetPresented = true },
                        onOpenVault: { viewModel.isVaultSheetPresented = true }
                    )

                    filesHeroCard
                    filterPillsStrip

                    if viewModel.filteredFileItems.isEmpty {
                        emptyFilesCard
                    } else {
                        VStack(spacing: 10) {
                            ForEach(viewModel.filteredFileItems) { item in
                                fileItemCard(item)
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 18)
            }
            .safeAreaInset(edge: .bottom) {
                if viewModel.selectedFilesBytes > 0 {
                    filesCleanupDock
                }
            }
        }
        .fileImporter(
            isPresented: $isFolderImporterPresented,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let first = urls.first {
                viewModel.handlePickedFolder(first)
            }
        }
        .alert(localizer.t(.removeSelectedFilesAlertTitle), isPresented: $showDeleteConfirmation) {
            Button(localizer.t(.cancelButton), role: .cancel) {}
            Button(
                localizer.f(.buttonWithCount, localizer.t(.removeFilesButton), viewModel.selectedFileIDs.count),
                role: .destructive
            ) {
                viewModel.removeSelectedFiles()
            }
        } message: {
            let formattedBytes = ByteFormatting.string(fromByteCount: viewModel.selectedFilesBytes, locale: loc)
            Text(
                viewModel.isDemoMode
                    ? localizer.f(.removeSelectedFilesDemoMessage, viewModel.selectedFileIDs.count, formattedBytes)
                    : localizer.f(.removeSelectedFilesLiveMessage, viewModel.selectedFileIDs.count, formattedBytes)
            )
        }
    }

    private var filesHeroCard: some View {
        let loc = localizer.resolvedLocale
        let dupCount = viewModel.fileItems.filter { $0.reasons.contains(.exactDuplicate) }.count
        let imgCount = viewModel.oversizedImageFileItems.count

        return GlassBentoCard(cornerRadius: 22, padding: 17, tint: AppTab.files.primaryAurora) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 6) {
                            Image(systemName: "externaldrive.fill.badge.timemachine")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(AppTab.files.secondaryAurora)
                            Text(localizer.t(.downloadsArchivesEyebrow))
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.9)
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }

                        Text(ByteFormatting.string(fromByteCount: viewModel.totalFilesClutterBytes, locale: loc))
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(AppTab.files.heroMetricGradient)

                        Text(
                            viewModel.scannedFolderLabels.isEmpty
                                ? localizer.t(.pickDownloadsHint)
                                : viewModel.scannedFolderLabels.joined(separator: " · ")
                        )
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.84))
                            .lineLimit(1)
                    }

                    Spacer()

                    Button {
                        isFolderImporterPresented = true
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 13, weight: .semibold))
                            Text(localizer.t(.pickFolderButton))
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(AppTab.files.accentGradient))
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 10) {
                    statChip(
                        icon: "doc.on.doc.fill",
                        text: localizer.f(.countWithLabel, dupCount, localizer.t(.filterDuplicates))
                    )
                    statChip(
                        icon: "photo.badge.arrow.down.fill",
                        text: localizer.f(.countWithLabel, imgCount, localizer.t(.filterOversizedImages))
                    )
                }
            }
        }
    }

    private func statChip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(AppTab.files.secondaryAurora)
            Text(text)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AuroraPalette.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.white.opacity(0.06)))
    }

    private var filterPillsStrip: some View {
        let loc = localizer.resolvedLocale
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(AppViewModel.FileFilterOption.allCases) { option in
                    let active = viewModel.fileFilter == option
                    Button {
                        viewModel.fileFilter = option
                    } label: {
                        Text(option.localizedTitle(in: loc))
                            .font(.system(size: 12, weight: active ? .semibold : .medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule().fill(
                                    active
                                        ? AnyShapeStyle(AppTab.files.accentGradient)
                                        : AnyShapeStyle(Color.white.opacity(0.07))
                                )
                            )
                            .overlay(
                                Capsule().strokeBorder(Color.white.opacity(active ? 0.28 : 0.12), lineWidth: 0.7)
                            )
                            .foregroundStyle(.white.opacity(active ? 1.0 : 0.78))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var emptyFilesCard: some View {
        GlassBentoCard(cornerRadius: 20, padding: 22) {
            VStack(spacing: 10) {
                Image(systemName: "folder.badge.questionmark")
                    .font(.system(size: 28))
                    .foregroundStyle(AppTab.files.secondaryAurora)
                Text(localizer.t(.noMatchingFilesTitle))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Text(localizer.t(.noMatchingFilesBody))
                    .font(.system(size: 13))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func fileItemCard(_ item: FileClutterItem) -> some View {
        let loc = localizer.resolvedLocale
        let isSelected = viewModel.selectedFileIDs.contains(item.id)
        let sortedReasons = FileClutterReason.allCases.filter { item.reasons.contains($0) }

        return GlassBentoCard(cornerRadius: 17, padding: 13) {
            HStack(alignment: .top, spacing: 11) {
                Button {
                    viewModel.toggleFileSelection(item.id)
                } label: {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(
                            isSelected
                                ? AnyShapeStyle(AppTab.files.accentGradient)
                                : AnyShapeStyle(Color.white.opacity(0.32))
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
                .accessibilityLabel(Text(verbatim: item.fileName))
                .accessibilityAddTraits(isSelected ? .isSelected : [])

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(item.fileName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Spacer()
                        Text(item.localizedFormattedSize(in: loc))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                    }

                    Text(item.relativePath)
                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                        .foregroundStyle(AuroraPalette.textSecondary)
                        .lineLimit(1)

                    if let orig = item.duplicateOfRelativePath {
                        HStack(spacing: 4) {
                            Image(systemName: "equal.circle.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(AppTab.files.secondaryAurora)
                            Text(localizer.f(.sha256DuplicateOfLine, orig))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(AppTab.files.secondaryAurora)
                                .lineLimit(1)
                        }
                    }

                    HStack(spacing: 6) {
                        ForEach(sortedReasons.prefix(2), id: \.rawValue) { reason in
                            Text(reason.localizedBadgeTitle(in: loc))
                                .font(.system(size: 10, weight: .semibold))
                                .lineLimit(1)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule().fill(
                                        reason == .exactDuplicate || reason == .oversizedImage
                                            ? AppTab.files.primaryAurora.opacity(0.22)
                                            : Color.white.opacity(0.08)
                                    )
                                )
                                .foregroundStyle(
                                    reason == .exactDuplicate || reason == .oversizedImage
                                        ? AppTab.files.secondaryAurora
                                        : AuroraPalette.textSecondary
                                )
                        }

                        Spacer()

                        if item.isCompressibleImage {
                            Button {
                                viewModel.squeezeFileClutterImage(item)
                            } label: {
                                HStack(spacing: 3) {
                                    Image(systemName: "photo.badge.arrow.down.fill")
                                    Text(localizer.t(.squeezeButton))
                                }
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3.5)
                                .background(Capsule().fill(AppTab.files.accentGradient))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }

                        Button {
                            viewModel.protectFile(item)
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "lock.shield")
                                Text(localizer.t(.protectButton))
                            }
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        Text(localizer.f(.whySafeLine, item.primaryReason.localizedSafetyReason(in: loc)))
                            .font(.system(size: 10.5))
                            .foregroundStyle(AuroraPalette.textMuted)
                            .lineLimit(1)
                    }
                }
            }
        }
    }

    private var filesCleanupDock: some View {
        let loc = localizer.resolvedLocale
        let reclaimStr = ByteFormatting.string(fromByteCount: viewModel.selectedFilesBytes, locale: loc)
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(localizer.f(.selectedCountSummary, viewModel.selectedFileIDs.count))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AuroraPalette.textSecondary)
                Text(localizer.f(.reclaimAmountLine, reclaimStr))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }

            Spacer()

            Button {
                showDeleteConfirmation = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 13, weight: .bold))
                    Text(localizer.t(.removeFilesButton))
                        .font(.system(size: 14, weight: .semibold))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
                .background(Capsule().fill(AppTab.files.accentGradient))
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
