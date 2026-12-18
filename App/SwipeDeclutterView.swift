import SwiftUI
import UIKit
import ClearMyiPhoneCore

struct SwipeDeclutterView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @Environment(\.dismiss) private var dismiss

    @State private var dragOffset: CGSize = .zero
    @State private var didCrossThresholdHaptic: Bool = false

    private let swipeThreshold: CGFloat = 105

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackgroundView(tab: .declutter)

                VStack(spacing: 14) {
                    filterStrip
                    stagedSavingsBar

                    Spacer(minLength: 4)

                    cardDeckStage

                    Spacer(minLength: 4)

                    tactileControlsRow

                    if viewModel.swipeEngine.stagedTrashCount > 0 {
                        commitStagedTrashButton
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .navigationTitle(localizer.t(.swipeDeclutterTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        viewModel.swipeUndoLast()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.uturn.backward.circle.fill")
                            Text(localizer.t(.undoButton))
                        }
                        .font(.system(size: 14, weight: .semibold))
                    }
                    .disabled(!viewModel.swipeEngine.canUndo)
                    .foregroundStyle(viewModel.swipeEngine.canUndo ? AppTab.declutter.secondaryAurora : Color.white.opacity(0.32))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(localizer.t(.doneButton)) { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var filterOptions: [SwipeDeckFilter] {
        let loc = localizer.resolvedLocale
        var list: [SwipeDeckFilter] = [.recent, .similarBursts, .screenshots]
        for bucket in viewModel.swipeMonthBuckets(in: loc).prefix(6) {
            list.append(.month(id: bucket.id, label: bucket.label))
        }
        return list
    }

    private var filterStrip: some View {
        let loc = localizer.resolvedLocale
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filterOptions) { option in
                    let active = viewModel.swipeEngine.filter.id == option.id
                    Button {
                        dragOffset = .zero
                        viewModel.setSwipeFilter(option)
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: option.symbolName)
                                .font(.system(size: 11, weight: .semibold))
                            Text(option.localizedTitle(in: loc))
                                .font(.system(size: 12, weight: active ? .semibold : .medium))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule().fill(
                                active
                                    ? AnyShapeStyle(AppTab.declutter.accentGradient)
                                    : AnyShapeStyle(Color.white.opacity(0.08))
                            )
                        )
                        .overlay(
                            Capsule().strokeBorder(Color.white.opacity(active ? 0.30 : 0.12), lineWidth: 0.7)
                        )
                        .foregroundStyle(.white.opacity(active ? 1.0 : 0.78))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var stagedSavingsBar: some View {
        let loc = localizer.resolvedLocale
        return GlassBentoCard(cornerRadius: 16, padding: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(localizer.t(.stagedSavingsEyebrow))
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(AuroraPalette.textMuted)
                    Text(ByteFormatting.string(fromByteCount: viewModel.swipeEngine.stagedSavingsBytes, locale: loc))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(AppTab.declutter.heroMetricGradient)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(
                        localizer.f(
                            .swipeStagedAndKeptSummary,
                            viewModel.swipeEngine.stagedTrashCount,
                            viewModel.swipeEngine.keptIDs.count
                        )
                    )
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                    Text(localizer.f(.swipeRemainingInDeckSummary, viewModel.swipeEngine.remainingCount))
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            }
        }
    }

    private var cardDeckStage: some View {
        ZStack {
            if let next = viewModel.swipeEngine.nextCard {
                let dragProgress = min(1.0, abs(dragOffset.width) / swipeThreshold)
                swipeCardView(next, isTopCard: false)
                    .scaleEffect(0.93 + (0.07 * dragProgress))
                    .opacity(0.58 + (0.42 * dragProgress))
                    .offset(y: 12 * (1.0 - dragProgress))
            }

            if let current = viewModel.swipeEngine.currentCard {
                swipeCardView(current, isTopCard: true)
                    // VoiceOver can't swipe the card: offer the same two decisions as
                    // actions (swipe up/down on the card, then double-tap).
                    .accessibilityElement(children: .combine)
                    .accessibilityAction(named: Text(localizer.t(.keepPhotoButton))) {
                        commitAnimatedSwipe(direction: 1) { viewModel.swipeKeepCurrent() }
                    }
                    .accessibilityAction(named: Text(localizer.t(.stageTrashButton))) {
                        commitAnimatedSwipe(direction: -1) { viewModel.swipeStageCurrentForTrash() }
                    }
                    .offset(x: dragOffset.width, y: dragOffset.height * 0.25)
                    .rotationEffect(.degrees(Double(dragOffset.width / 18.0)))
                    .overlay(alignment: .topLeading) {
                        if dragOffset.width > 24 {
                            decisionStamp(
                                text: localizer.t(.swipeStampKeep),
                                color: AuroraPalette.keeperEmerald,
                                opacity: Double(min(1.0, (dragOffset.width - 20) / 85.0))
                            )
                            .padding(20)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if dragOffset.width < -24 {
                            decisionStamp(
                                text: localizer.t(.swipeStampStageTrash),
                                color: Color(red: 0.98, green: 0.32, blue: 0.44),
                                opacity: Double(min(1.0, (-dragOffset.width - 20) / 85.0))
                            )
                            .padding(20)
                        }
                    }
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                dragOffset = value.translation
                                let crossed = abs(value.translation.width) >= swipeThreshold
                                if crossed && !didCrossThresholdHaptic {
                                    didCrossThresholdHaptic = true
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                } else if !crossed {
                                    didCrossThresholdHaptic = false
                                }
                            }
                            .onEnded { value in
                                didCrossThresholdHaptic = false
                                if value.translation.width <= -swipeThreshold {
                                    commitAnimatedSwipe(direction: -1) {
                                        viewModel.swipeStageCurrentForTrash()
                                    }
                                } else if value.translation.width >= swipeThreshold {
                                    commitAnimatedSwipe(direction: 1) {
                                        viewModel.swipeKeepCurrent()
                                    }
                                } else {
                                    withAnimation(.spring(response: 0.30, dampingFraction: 0.76)) {
                                        dragOffset = .zero
                                    }
                                }
                            }
                    )
            } else {
                emptyDeckCard
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 370)
    }

    private func swipeCardView(_ item: MediaCandidate, isTopCard: Bool) -> some View {
        let loc = localizer.resolvedLocale
        return GlassBentoCard(cornerRadius: 24, padding: 12) {
            VStack(alignment: .leading, spacing: 11) {
                ZStack(alignment: .topTrailing) {
                    MediaThumbnailView(candidate: item, cornerRadius: 17)
                        .frame(maxWidth: .infinity)
                        .frame(height: 256)

                    HStack(spacing: 6) {
                        Text(item.localizedFormattedSize(in: loc))
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.black.opacity(0.68)))
                            .foregroundStyle(.white)

                        if item.isLivePhoto {
                            Label(localizer.t(.liveBadge), systemImage: "livephoto")
                                .font(.system(size: 11, weight: .semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(Color.black.opacity(0.68)))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(10)
                }

                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.localizedTitle(in: loc))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(localizer.f(.pairSeparatedByDot, item.localizedSubtitle(in: loc), item.resolutionLabel))
                            .font(.system(size: 12))
                            .foregroundStyle(AuroraPalette.textSecondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    if isTopCard {
                        Button {
                            viewModel.protectMedia(item)
                        } label: {
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .padding(9)
                                .background(Circle().fill(Color.white.opacity(0.09)))
                                .foregroundStyle(AuroraPalette.keeperEmerald)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(localizer.t(.keepProtectedInVaultAccessibility))
                    }
                }
            }
        }
    }

    private func decisionStamp(text: String, color: Color, opacity: Double) -> some View {
        Text(text)
            .font(.system(size: 16, weight: .heavy))
            .tracking(1.2)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.black.opacity(0.62))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(color, lineWidth: 2.2)
            )
            .foregroundStyle(color)
            .opacity(opacity)
    }

    private var emptyDeckCard: some View {
        GlassBentoCard(cornerRadius: 24, padding: 26) {
            VStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(AuroraPalette.keeperEmerald)
                Text(localizer.t(.deckCompleteTitle))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                Text(localizer.t(.deckCompleteBody))
                    .font(.system(size: 13))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var tactileControlsRow: some View {
        let hasCard = viewModel.swipeEngine.currentCard != nil
        return HStack(spacing: 22) {
            Button {
                commitAnimatedSwipe(direction: -1) {
                    viewModel.swipeStageCurrentForTrash()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "trash.fill")
                    Text(localizer.t(.stageTrashButton))
                }
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color(red: 0.96, green: 0.28, blue: 0.42).opacity(hasCard ? 0.22 : 0.08)))
                .overlay(Capsule().strokeBorder(Color(red: 0.96, green: 0.28, blue: 0.42).opacity(0.55), lineWidth: 1.0))
                .foregroundStyle(Color(red: 1.0, green: 0.48, blue: 0.58))
            }
            .buttonStyle(.plain)
            .disabled(!hasCard)

            Button {
                commitAnimatedSwipe(direction: 1) {
                    viewModel.swipeKeepCurrent()
                }
            } label: {
                HStack(spacing: 6) {
                    Text(localizer.t(.keepPhotoButton))
                    Image(systemName: "heart.fill")
                }
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(Capsule().fill(AuroraPalette.keeperEmerald.opacity(hasCard ? 0.22 : 0.08)))
                .overlay(Capsule().strokeBorder(AuroraPalette.keeperEmerald.opacity(0.55), lineWidth: 1.0))
                .foregroundStyle(AuroraPalette.keeperEmerald)
            }
            .buttonStyle(.plain)
            .disabled(!hasCard)
        }
    }

    private var commitStagedTrashButton: some View {
        let loc = localizer.resolvedLocale
        let reclaimStr = ByteFormatting.string(fromByteCount: viewModel.swipeEngine.stagedSavingsBytes, locale: loc)
        return Button {
            Task { await viewModel.commitSwipeStagedToTrash() }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(localizer.f(.buttonWithCount, localizer.t(.moveStagedToTrashButton), viewModel.swipeEngine.stagedTrashCount))
                        .font(.system(size: 14, weight: .bold))
                    Text(localizer.t(.recentlyDeletedRecoverySub))
                        .font(.system(size: 11, weight: .regular))
                        .opacity(0.85)
                }
                Spacer()
                Text(localizer.f(.reclaimAmountLine, reclaimStr))
                    .font(.system(size: 13, weight: .bold))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.black.opacity(0.26)))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTab.declutter.accentGradient)
            )
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }

    private func commitAnimatedSwipe(direction: CGFloat, action: @escaping () -> Void) {
        if reduceMotion {
            // Reduce Motion: skip the fly-off and apply the decision at once.
            dragOffset = .zero
            action()
            return
        }
        withAnimation(.easeOut(duration: 0.16)) {
            dragOffset = CGSize(width: direction * 420, height: 18)
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(150))
            dragOffset = .zero
            action()
        }
    }
}
