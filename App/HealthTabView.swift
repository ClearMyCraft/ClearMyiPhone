import SwiftUI
import UIKit
import ClearMyiPhoneCore

struct HealthTabView: View {
    @Bindable var viewModel: AppViewModel
    @ObservedObject private var localizer = AppLocalizer.shared
    @State private var showAllSystemDataComponents = false

    private let languageColumns: [GridItem] = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .health)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 15) {
                    TopHeaderBar(
                        subtitle: AppTab.health.localizedHeaderSubtitle(in: localizer.resolvedLocale),
                        isDemoMode: viewModel.isDemoMode,
                        protectedCount: viewModel.protectedEntries.count,
                        onOpenHistory: { viewModel.isHistorySheetPresented = true },
                        onOpenVault: { viewModel.isVaultSheetPresented = true }
                    )

                    storageGaugeCard
                    languagePickerCard
                    whatGrewSinceLastScanCard
                    systemDataExplainerCard
                    cleanupHistoryLauncherCard
                    scheduleAndShortcutsCard
                    telemetryGrid
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
        }
    }

    // MARK: - 1. Storage Breakdown Gauge

    private var storageGaugeCard: some View {
        let loc = localizer.resolvedLocale
        let snap = viewModel.storageSnapshot
        return GlassBentoCard(cornerRadius: 22, padding: 18, tint: AppTab.health.primaryAurora) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Image(systemName: "iphone.gen3")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(AppTab.health.secondaryAurora)
                            Text(localizer.t(.storageBreakdownEyebrow))
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.9)
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }

                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(ByteFormatting.string(fromByteCount: snap.availableImportantBytes, locale: loc))
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(AppTab.health.heroMetricGradient)
                            Text(localizer.t(.availableLabel))
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }
                    }

                    Spacer()

                    Text(localizer.f(.usedPercentFullBadge, snap.usedPercentageInt))
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(AppTab.health.primaryAurora.opacity(0.20)))
                        .foregroundStyle(AppTab.health.primaryAurora)
                }

                GeometryReader { geo in
                    let totalW = geo.size.width
                    let usedW = max(14, totalW * snap.usedFraction)
                    let purgeW = max(8, totalW * snap.purgeableFraction)

                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.09))

                        HStack(spacing: 2) {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTab.health.primaryAurora, AppTab.health.secondaryAurora],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: min(totalW, usedW))

                            if snap.purgeableSystemBytes > 0 {
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(Color(red: 0.96, green: 0.68, blue: 0.22).opacity(0.85))
                                    .frame(width: min(max(0, totalW - usedW), purgeW))
                            }
                        }
                        .clipShape(Capsule())
                    }
                }
                .frame(height: 14)

                HStack(spacing: 14) {
                    legendMetric(
                        dot: AppTab.health.primaryAurora,
                        label: localizer.t(.usedLabel),
                        value: ByteFormatting.string(fromByteCount: snap.usedBytes, locale: loc)
                    )
                    legendMetric(
                        dot: Color(red: 0.96, green: 0.68, blue: 0.22),
                        label: localizer.t(.iosPurgeableLabel),
                        value: ByteFormatting.string(fromByteCount: snap.purgeableSystemBytes, locale: loc)
                    )
                    legendMetric(
                        dot: Color.white.opacity(0.32),
                        label: localizer.t(.reclaimableLabel),
                        value: ByteFormatting.string(fromByteCount: viewModel.combinedReclaimableBytes, locale: loc)
                    )
                }
            }
        }
    }

    private func legendMetric(dot: Color, label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                Circle().fill(dot).frame(width: 7, height: 7)
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AuroraPalette.textMuted)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - 2. Live 6-Language Switcher Card

    private var languagePickerCard: some View {
        let isSystem = localizer.isUsingSystemDefault
        let systemLocale = localizer.detectedSystemLocale

        return GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Label(localizer.t(.languageCardHeader), systemImage: "globe")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Text(localizer.resolvedLocale.nativeDisplayName)
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3.5)
                        .background(Capsule().fill(AppTab.health.primaryAurora.opacity(0.20)))
                        .foregroundStyle(AppTab.health.secondaryAurora)
                }

                Text(localizer.t(.languageCardSubtitle))
                    .font(.system(size: 11.5))
                    .foregroundStyle(AuroraPalette.textSecondary)

                // System Default pill
                Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    localizer.selectedOverride = nil
                    viewModel.refreshForLocale(localizer.resolvedLocale)
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: isSystem ? "checkmark.circle.fill" : "iphone")
                            .font(.system(size: 13, weight: .semibold))
                        Text(localizer.f(.systemDefaultWithLanguage, systemLocale.nativeDisplayName))
                            .font(.system(size: 12.5, weight: isSystem ? .bold : .medium))
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                isSystem
                                    ? AnyShapeStyle(AppTab.health.accentGradient)
                                    : AnyShapeStyle(Color.white.opacity(0.07))
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.white.opacity(isSystem ? 0.30 : 0.12), lineWidth: 0.7)
                    )
                    .foregroundStyle(.white.opacity(isSystem ? 1.0 : 0.84))
                }
                .buttonStyle(.plain)

                // 6-language grid: English, Español, Deutsch, Français, 日本語, 简体中文
                LazyVGrid(columns: languageColumns, spacing: 8) {
                    ForEach(AppLocale.allCases) { option in
                        let selected = localizer.selectedOverride == option
                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            localizer.selectedOverride = option
                            viewModel.refreshForLocale(localizer.resolvedLocale)
                        } label: {
                            Text(option.nativeDisplayName)
                                .font(.system(size: 12.5, weight: selected ? .bold : .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8.5)
                                .padding(.horizontal, 6)
                                .background(
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .fill(
                                            selected
                                                ? AnyShapeStyle(AppTab.health.accentGradient)
                                                : AnyShapeStyle(Color.white.opacity(0.07))
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .strokeBorder(Color.white.opacity(selected ? 0.30 : 0.12), lineWidth: 0.7)
                                )
                                .foregroundStyle(.white.opacity(selected ? 1.0 : 0.82))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - 3. Storage Trend History ("What Grew Since Last Scan")

    @ViewBuilder
    private var whatGrewSinceLastScanCard: some View {
        let loc = localizer.resolvedLocale
        if let comp = viewModel.trendComparison {
            GlassBentoCard(cornerRadius: 20, padding: 15) {
                VStack(alignment: .leading, spacing: 11) {
                    HStack {
                        Label(localizer.t(.whatGrewHeader), systemImage: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()
                        let freeDelta = comp.freeSpaceDeltaBytes
                        let absFree = ByteFormatting.string(fromByteCount: abs(freeDelta), locale: loc)
                        Text(freeDelta >= 0 ? localizer.f(.positiveValue, absFree) : localizer.f(.negativeValue, absFree))
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule().fill(
                                    (freeDelta >= 0 ? AuroraPalette.keeperEmerald : Color.orange).opacity(0.18)
                                )
                            )
                            .foregroundStyle(freeDelta >= 0 ? AuroraPalette.keeperEmerald : .orange)
                    }

                    ForEach(comp.categoryDeltas.prefix(3)) { delta in
                        HStack {
                            Text(delta.localizedCategoryName(in: loc))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.9))
                            Spacer()
                            Text(delta.localizedFormattedSignedDelta(in: loc))
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(delta.didGrow ? Color(red: 0.98, green: 0.62, blue: 0.26) : AuroraPalette.keeperEmerald)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(0.05)))
                    }

                    let points = Array(viewModel.trendSnapshots.suffix(5))
                    if points.count >= 2 {
                        let maxFree = max(1, points.map(\.freeBytes).max() ?? 1)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(localizer.f(.buttonWithCount, localizer.t(.freeSpaceTrendLabel), points.count))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(AuroraPalette.textMuted)

                            HStack(alignment: .bottom, spacing: 8) {
                                ForEach(points) { pt in
                                    let ratio = max(0.18, Double(pt.freeBytes) / Double(maxFree))
                                    VStack(spacing: 4) {
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(AppTab.health.accentGradient)
                                            .frame(height: CGFloat(34.0 * ratio))
                                        Text(ByteFormatting.string(fromByteCount: pt.freeBytes, locale: loc))
                                            .font(.system(size: 9, weight: .medium))
                                            .foregroundStyle(AuroraPalette.textMuted)
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                        .padding(.top, 2)
                    }
                }
            }
        }
    }

    // MARK: - 4. Unmasking iOS "System Data" & Known-Bug Detector

    private var systemDataExplainerCard: some View {
        let loc = localizer.resolvedLocale
        let diag = viewModel.systemDataDiagnosis
        let components = viewModel.systemDataComponents
        let visibleComponents = showAllSystemDataComponents ? components : Array(components.prefix(3))

        return GlassBentoCard(
            cornerRadius: 20,
            padding: 15,
            tint: diag.isAnomalous ? Color.orange : AppTab.health.primaryAurora
        ) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Label(localizer.t(.unmaskingSystemDataHeader), systemImage: "magnifyingglass.circle.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Text(diag.severity.localizedBadgeTitle(in: loc))
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3.5)
                        .background(
                            Capsule().fill((diag.isAnomalous ? Color.orange : AuroraPalette.keeperEmerald).opacity(0.20))
                        )
                        .foregroundStyle(diag.isAnomalous ? .orange : AuroraPalette.keeperEmerald)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(diag.headline)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(diag.isAnomalous ? Color(red: 1.0, green: 0.76, blue: 0.34) : .white)
                    Text(diag.plainSummary)
                        .font(.system(size: 12))
                        .foregroundStyle(AuroraPalette.textSecondary)

                    if diag.isAnomalous {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(diag.remediationSteps, id: \.self) { step in
                                Text(step)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.white.opacity(0.88))
                            }
                        }
                        .padding(.top, 3)

                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "gearshape.fill")
                                Text(localizer.t(.openIOSSettingsButton))
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.orange.opacity(0.24)))
                            .foregroundStyle(Color(red: 1.0, green: 0.78, blue: 0.36))
                            .padding(.top, 3)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(11)
                .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Color.white.opacity(0.05)))

                ForEach(visibleComponents) { comp in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: comp.symbolName)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(AppTab.health.secondaryAurora)
                            Text(comp.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(comp.scope.localizedTitle(in: loc))
                                .font(.system(size: 9.5, weight: .bold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2.5)
                                .background(
                                    Capsule().fill(
                                        (comp.scope == .cleanableInApp ? AuroraPalette.keeperEmerald : Color.white).opacity(0.14)
                                    )
                                )
                                .foregroundStyle(comp.scope == .cleanableInApp ? AuroraPalette.keeperEmerald : AuroraPalette.textSecondary)
                        }
                        Text(comp.plainExplanation)
                            .font(.system(size: 11.5))
                            .foregroundStyle(AuroraPalette.textSecondary)
                        Text(comp.actionHint)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(AppTab.health.secondaryAurora)
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.04)))
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showAllSystemDataComponents.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(showAllSystemDataComponents ? localizer.t(.showFewerBuckets) : localizer.t(.showAllSystemDataBuckets))
                        Image(systemName: showAllSystemDataComponents ? "chevron.up" : "chevron.down")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppTab.health.secondaryAurora)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 5. Cleanup History, Recovery & Log Export (.txt)

    private var cleanupHistoryLauncherCard: some View {
        let loc = localizer.resolvedLocale
        let lifetimeStr = ByteFormatting.string(fromByteCount: viewModel.lifetimeReclaimedBytes, locale: loc)

        return Button {
            viewModel.isHistorySheetPresented = true
        } label: {
            GlassBentoCard(cornerRadius: 18, padding: 15) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppTab.health.primaryAurora.opacity(0.18))
                            .frame(width: 42, height: 42)
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(AppTab.health.primaryAurora)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(localizer.t(.cleanupHistoryCardTitle))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(localizer.f(.cleanupHistorySummaryLine, viewModel.cleanupEntries.count, lifetimeStr))
                            .font(.system(size: 11.5))
                            .foregroundStyle(AuroraPalette.textSecondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AuroraPalette.textMuted)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 6. Scheduled Reminders, Low-Storage Alerts & Apple Shortcuts

    private var scheduleAndShortcutsCard: some View {
        let loc = localizer.resolvedLocale
        return GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 12) {
                Label(localizer.t(.schedulesHeader), systemImage: "bell.badge.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                VStack(alignment: .leading, spacing: 6) {
                    Text(localizer.t(.scheduledReminderTitle))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))

                    HStack(spacing: 8) {
                        ForEach(ScanReminderCadence.allCases) { cadence in
                            let active = viewModel.scanReminderCadence == cadence
                            Button {
                                viewModel.updateReminderCadence(cadence)
                            } label: {
                                Text(cadence.localizedTitle(in: loc))
                                    .font(.system(size: 12, weight: active ? .bold : .medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(
                                        Capsule().fill(
                                            active
                                                ? AnyShapeStyle(AppTab.health.accentGradient)
                                                : AnyShapeStyle(Color.white.opacity(0.07))
                                        )
                                    )
                                    .foregroundStyle(.white.opacity(active ? 1.0 : 0.78))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text(viewModel.scanReminderCadence.localizedScheduleDescription(in: loc))
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textMuted)
                }

                Divider().overlay(Color.white.opacity(0.10))

                VStack(alignment: .leading, spacing: 6) {
                    Text(localizer.t(.lowStorageAlertTitle))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))

                    HStack(spacing: 7) {
                        ForEach(LowStorageAlertThreshold.allCases) { threshold in
                            let active = viewModel.lowStorageThreshold == threshold
                            Button {
                                viewModel.updateLowStorageThreshold(threshold)
                            } label: {
                                Text(threshold.localizedTitle(in: loc))
                                    .font(.system(size: 12, weight: active ? .bold : .medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(
                                        Capsule().fill(
                                            active
                                                ? AnyShapeStyle(AppTab.health.accentGradient)
                                                : AnyShapeStyle(Color.white.opacity(0.07))
                                        )
                                    )
                                    .foregroundStyle(.white.opacity(active ? 1.0 : 0.78))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Divider().overlay(Color.white.opacity(0.10))

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Image(systemName: "bolt.horizontal.circle.fill")
                            .foregroundStyle(AppTab.health.secondaryAurora)
                        Text(localizer.t(.shortcutsReadyTitle))
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Text(localizer.t(.shortcutsReadyBody))
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            }
        }
    }

    // MARK: - 7. Thermal & Power Telemetry

    private var telemetryGrid: some View {
        let loc = localizer.resolvedLocale
        let snap = viewModel.storageSnapshot
        return HStack(spacing: 12) {
            GlassBentoCard(cornerRadius: 18, padding: 14) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Image(systemName: "thermometer.medium")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppTab.health.primaryAurora)
                        Spacer()
                        Text(snap.thermalLevel.localizedTitle(in: loc))
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTab.health.primaryAurora.opacity(0.18)))
                            .foregroundStyle(AppTab.health.primaryAurora)
                    }
                    Text(localizer.t(.thermalStateTitle))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(snap.thermalLevel.localizedStatusDescription(in: loc))
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textSecondary)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            GlassBentoCard(cornerRadius: 18, padding: 14) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Image(systemName: snap.isLowPowerModeEnabled ? "battery.25percent" : "bolt.shield.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppTab.health.secondaryAurora)
                        Spacer()
                        Text(snap.isLowPowerModeEnabled ? localizer.t(.lowPowerBadge) : localizer.t(.fullSpeedBadge))
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTab.health.secondaryAurora.opacity(0.18)))
                            .foregroundStyle(AppTab.health.secondaryAurora)
                    }
                    Text(localizer.t(.powerBudgetTitle))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(snap.isLowPowerModeEnabled ? localizer.t(.lowPowerStatusBody) : localizer.t(.fullSpeedStatusBody))
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textSecondary)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
