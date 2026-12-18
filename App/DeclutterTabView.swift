import SwiftUI
import ClearMyiPhoneCore

struct DeclutterTabView: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @State private var pulseHalo = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .declutter)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    TopHeaderBar(
                        subtitle: AppTab.declutter.localizedHeaderSubtitle(in: localizer.resolvedLocale),
                        isDemoMode: viewModel.isDemoMode,
                        protectedCount: viewModel.protectedEntries.count,
                        onOpenHistory: { viewModel.isHistorySheetPresented = true },
                        onOpenVault: { viewModel.isVaultSheetPresented = true }
                    )

                    if !viewModel.hasCompletedInitialScan && !viewModel.isDemoMode {
                        welcomePermissionCard
                    } else {
                        heroReclaimCard
                        quickToolsBentoRow
                        categoryBentoSection
                        safetyPledgeCard
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 18)
            }
            .safeAreaInset(edge: .bottom) {
                if viewModel.hasCompletedInitialScan && viewModel.selectedMediaBytes > 0 {
                    floatingCleanupDock
                }
            }
        }
        .onAppear {
            // Reduce Motion: keep the halo still instead of breathing forever.
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulseHalo = true
            }
        }
    }

    private var welcomePermissionCard: some View {
        GlassBentoCard(cornerRadius: 24, padding: 20, tint: AppTab.declutter.primaryAurora) {
            VStack(spacing: 16) {
                scanOrbButton(size: 92)

                VStack(spacing: 6) {
                    Text(localizer.t(.welcomeTitle))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    Text(localizer.t(.welcomeBody))
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(AuroraPalette.textSecondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 10) {
                    Button {
                        Task { await viewModel.runSmartScan() }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                            Text(localizer.t(.scanPhotoLibraryButton))
                                .font(.system(size: 15, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppTab.declutter.accentGradient)
                        )
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)

                    Button {
                        viewModel.enableDemoMode()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "wand.and.stars")
                            Text(localizer.t(.tryDemoLibraryButton))
                                .font(.system(size: 14, weight: .medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.08))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.8)
                        )
                        .foregroundStyle(.white.opacity(0.92))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var heroReclaimCard: some View {
        let loc = localizer.resolvedLocale
        return GlassBentoCard(cornerRadius: 24, padding: 18, tint: AppTab.declutter.primaryAurora) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(AuroraPalette.keeperEmerald)
                            .frame(width: 7, height: 7)
                        Text(localizer.t(.smartDeclutterEyebrow))
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.9)
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }

                    Text(ByteFormatting.string(fromByteCount: viewModel.totalReclaimableMediaBytes, locale: loc))
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(AppTab.declutter.heroMetricGradient)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Text(localizer.t(.readyToReclaimSubtitle))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.84))

                    Text(viewModel.scanStageState.localizedText(in: loc))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(AuroraPalette.textMuted)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                scanOrbButton(size: 76)
            }
        }
    }

    private func scanOrbButton(size: CGFloat) -> some View {
        Button {
            Task { await viewModel.runSmartScan() }
        } label: {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                AppTab.declutter.primaryAurora.opacity(pulseHalo ? 0.45 : 0.22),
                                AppTab.declutter.secondaryAurora.opacity(0.0)
                            ],
                            center: .center,
                            startRadius: 8,
                            endRadius: size * 0.72
                        )
                    )
                    .frame(width: size * 1.24, height: size * 1.24)

                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 3.5)
                    .frame(width: size, height: size)

                Circle()
                    .trim(from: 0, to: viewModel.isScanning ? viewModel.scanProgress : 1.0)
                    .stroke(
                        AppTab.declutter.accentGradient,
                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: size, height: size)
                    .animation(.easeInOut(duration: 0.25), value: viewModel.scanProgress)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                AppTab.declutter.primaryAurora.opacity(0.92),
                                AppTab.declutter.secondaryAurora.opacity(0.86)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size - 14, height: size - 14)
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.35), lineWidth: 0.9)
                    )
                    .shadow(color: AppTab.declutter.primaryAurora.opacity(0.45), radius: 10, y: 4)

                VStack(spacing: 2) {
                    Image(systemName: viewModel.isScanning ? "rays" : "arrow.trianglehead.2.clockwise")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                    Text(
                        viewModel.isScanning
                            ? localizer.f(.percentValue, Int(viewModel.scanProgress * 100))
                            : localizer.t(.scanOrbLabel)
                    )
                        .font(.system(size: 11, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 4)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(localizer.t(.scanOrbLabel))
    }

    private var quickToolsBentoRow: some View {
        let loc = localizer.resolvedLocale
        let estSavings = ByteFormatting.string(fromByteCount: viewModel.estimatedOptimizerTotalSavingsBytes, locale: loc)

        return HStack(spacing: 11) {
            Button {
                viewModel.isSwipeSheetPresented = true
            } label: {
                GlassBentoCard(cornerRadius: 18, padding: 13, tint: AppTab.declutter.secondaryAurora) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "hand.draw.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(AppTab.declutter.secondaryAurora)
                            Spacer()
                            Text(localizer.f(.cardsCountBadge, viewModel.swipeEngine.remainingCount))
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2.5)
                                .background(Capsule().fill(Color.white.opacity(0.10)))
                                .foregroundStyle(.white.opacity(0.88))
                        }
                        Text(localizer.t(.swipeDeclutterTitle))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(localizer.t(.swipeDeclutterSubtitle))
                            .font(.system(size: 11))
                            .foregroundStyle(AuroraPalette.textSecondary)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)

            Button {
                viewModel.isOptimizerSheetPresented = true
            } label: {
                GlassBentoCard(cornerRadius: 18, padding: 13, tint: Color(red: 0.98, green: 0.56, blue: 0.24)) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "film.circle.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Color(red: 0.98, green: 0.62, blue: 0.26))
                            Spacer()
                            Text(localizer.f(.approxValue, estSavings))
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2.5)
                                .background(Capsule().fill(Color.white.opacity(0.10)))
                                .foregroundStyle(AuroraPalette.keeperEmerald)
                        }
                        Text(localizer.t(.mediaOptimizerCardTitle))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(localizer.t(.mediaOptimizerCardSubtitle))
                            .font(.system(size: 11))
                            .foregroundStyle(AuroraPalette.textSecondary)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var categoryBentoSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Text(localizer.t(.mediaCategoriesHeader))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Text(localizer.t(.mediaCategoriesHint))
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(AuroraPalette.textMuted)
            }

            ForEach(DeclutterCategory.allCases) { category in
                categoryRowCard(category)
            }
        }
    }

    private func categoryRowCard(_ category: DeclutterCategory) -> some View {
        let loc = localizer.resolvedLocale
        let items = viewModel.report.candidates(for: category)
        let totalBytes = viewModel.report.reclaimableBytes(for: category)
        let selectedInCat = viewModel.selectedCount(in: category)
        let allSelected = !items.isEmpty && selectedInCat == items.count

        return GlassBentoCard(cornerRadius: 18, padding: 13) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Button {
                        viewModel.toggleCategorySelection(category)
                    } label: {
                        Image(systemName: allSelected ? "checkmark.circle.fill" : (selectedInCat > 0 ? "minus.circle.fill" : "circle"))
                            .font(.system(size: 21, weight: .semibold))
                            .foregroundStyle(
                                selectedInCat > 0
                                    ? AnyShapeStyle(AppTab.declutter.accentGradient)
                                    : AnyShapeStyle(Color.white.opacity(0.32))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(localizer.t(.selectAllButton))

                    Button {
                        if category == .similarBursts {
                            viewModel.selectedTab = .similar
                        } else {
                            viewModel.activeCategoryDetail = category
                        }
                    } label: {
                        HStack(spacing: 11) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(categoryAccent(category).opacity(0.18))
                                    .frame(width: 38, height: 38)
                                Image(systemName: category.symbolName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(categoryAccent(category))
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(category.localizedTitle(in: loc))
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text(localizer.f(.categoryItemsSelectedSummary, items.count, selectedInCat))
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundStyle(AuroraPalette.textSecondary)
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text(ByteFormatting.string(fromByteCount: totalBytes, locale: loc))
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(.white)
                                HStack(spacing: 3) {
                                    Text(category.preselectByDefault ? localizer.t(.safeBadge) : localizer.t(.reviewBadge))
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundStyle(category.preselectByDefault ? AuroraPalette.keeperEmerald : AuroraPalette.textMuted)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundStyle(AuroraPalette.textMuted)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }

                if !items.isEmpty {
                    HStack(spacing: 7) {
                        ForEach(items.prefix(4)) { item in
                            MediaThumbnailView(candidate: item, cornerRadius: 9)
                                .frame(width: 52, height: 42)
                                .overlay(alignment: .bottomTrailing) {
                                    if viewModel.selectedMediaIDs.contains(item.id) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(.white, AppTab.declutter.primaryAurora)
                                            .padding(3)
                                    }
                                }
                        }
                        Spacer()
                        Text(category.localizedSubtitle(in: loc))
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(AuroraPalette.textMuted)
                            .lineLimit(2)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AuroraPalette.keeperEmerald)
                        Text(localizer.f(.whySafeLine, category.localizedSafetyReason(in: loc)))
                            .font(.system(size: 10.5, weight: .regular))
                            .foregroundStyle(AuroraPalette.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
        }
    }

    private func categoryAccent(_ category: DeclutterCategory) -> Color {
        switch category {
        case .similarBursts: return Color(red: 0.42, green: 0.52, blue: 1.0)
        case .screenshots:   return Color(red: 0.94, green: 0.36, blue: 0.68)
        case .largeVideos:   return Color(red: 0.98, green: 0.56, blue: 0.24)
        case .blurry:        return Color(red: 0.68, green: 0.42, blue: 0.98)
        case .livePhotos:    return Color(red: 0.16, green: 0.82, blue: 0.72)
        }
    }

    private var safetyPledgeCard: some View {
        GlassBentoCard(cornerRadius: 16, padding: 13) {
            HStack(spacing: 10) {
                Image(systemName: "trash.slash.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(AuroraPalette.keeperEmerald)
                VStack(alignment: .leading, spacing: 2) {
                    Text(localizer.t(.recentlyDeletedPledgeTitle))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(localizer.t(.recentlyDeletedPledgeBody))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            }
        }
    }

    private var floatingCleanupDock: some View {
        let loc = localizer.resolvedLocale
        let reclaimStr = ByteFormatting.string(fromByteCount: viewModel.selectedMediaBytes, locale: loc)

        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(localizer.f(.selectedCountSummary, viewModel.selectedMediaIDs.count))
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
                    Image(systemName: "sparkles")
                        .font(.system(size: 13, weight: .bold))
                    Text(localizer.t(.cleanSelectedButton))
                        .font(.system(size: 14, weight: .semibold))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .background(
                    Capsule().fill(AppTab.declutter.accentGradient)
                )
                .foregroundStyle(.white)
                .shadow(color: AppTab.declutter.primaryAurora.opacity(0.42), radius: 10, y: 4)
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

struct CategoryDetailSheet: View {
    @Bindable var viewModel: AppViewModel
    let category: DeclutterCategory
    @ObservedObject private var localizer = AppLocalizer.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let loc = localizer.resolvedLocale
        return NavigationStack {
            ZStack {
                AuroraBackgroundView(tab: .declutter)

                let items = viewModel.report.candidates(for: category)
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(items) { item in
                            let isSelected = viewModel.selectedMediaIDs.contains(item.id)
                            GlassBentoCard(cornerRadius: 16, padding: 12) {
                                HStack(spacing: 12) {
                                    MediaThumbnailView(candidate: item, cornerRadius: 11)
                                        .frame(width: 68, height: 68)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.localizedTitle(in: loc))
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text(item.localizedSubtitle(in: loc))
                                            .font(.system(size: 12))
                                            .foregroundStyle(AuroraPalette.textSecondary)
                                            .lineLimit(1)
                                        HStack(spacing: 8) {
                                            Text(item.localizedFormattedSize(in: loc))
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundStyle(.white.opacity(0.92))
                                            if let dur = item.formattedDuration {
                                                Text(dur)
                                                    .font(.system(size: 11, weight: .medium))
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 1.5)
                                                    .background(Capsule().fill(Color.white.opacity(0.10)))
                                                    .foregroundStyle(AuroraPalette.textSecondary)
                                            }
                                        }
                                    }

                                    Spacer()

                                    VStack(spacing: 10) {
                                        Button {
                                            viewModel.toggleMediaSelection(item.id)
                                        } label: {
                                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                                .font(.system(size: 22, weight: .semibold))
                                                .foregroundStyle(isSelected ? AppTab.declutter.secondaryAurora : Color.white.opacity(0.35))
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel(Text(verbatim: item.title))
                                        .accessibilityAddTraits(isSelected ? .isSelected : [])

                                        Button {
                                            viewModel.protectMedia(item)
                                        } label: {
                                            Image(systemName: "lock.shield")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundStyle(AuroraPalette.keeperEmerald)
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel(localizer.t(.protectButton))
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(category.localizedTitle(in: loc))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(localizer.t(.selectAllButton)) {
                        viewModel.toggleCategorySelection(category)
                    }
                    .foregroundStyle(AppTab.declutter.secondaryAurora)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(localizer.t(.doneButton)) { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
