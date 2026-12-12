import SwiftUI
import UIKit
import ClearMyiPhoneCore

struct HealthTabView: View {
    @Bindable var viewModel: AppViewModel
    @State private var showAllSystemDataComponents = false

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .health)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 15) {
                    TopHeaderBar(
                        subtitle: "System Data Explainer, Trends & Smart Schedules",
                        isDemoMode: viewModel.isDemoMode,
                        protectedCount: viewModel.protectedEntries.count,
                        onOpenHistory: { viewModel.isHistorySheetPresented = true },
                        onOpenVault: { viewModel.isVaultSheetPresented = true }
                    )

                    storageGaugeCard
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
        let snap = viewModel.storageSnapshot
        return GlassBentoCard(cornerRadius: 22, padding: 18, tint: AppTab.health.primaryAurora) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Image(systemName: "iphone.gen3")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(AppTab.health.secondaryAurora)
                            Text("IPHONE STORAGE BREAKDOWN")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.9)
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }

                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(ByteFormatting.string(fromByteCount: snap.availableImportantBytes))
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(AppTab.health.heroMetricGradient)
                            Text("available")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(AuroraPalette.textSecondary)
                        }
                    }

                    Spacer()

                    Text("\(snap.usedPercentageInt)% Full")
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
                        label: "Used",
                        value: ByteFormatting.string(fromByteCount: snap.usedBytes)
                    )
                    legendMetric(
                        dot: Color(red: 0.96, green: 0.68, blue: 0.22),
                        label: "iOS Purgeable",
                        value: ByteFormatting.string(fromByteCount: snap.purgeableSystemBytes)
                    )
                    legendMetric(
                        dot: Color.white.opacity(0.32),
                        label: "Reclaimable",
                        value: ByteFormatting.string(fromByteCount: viewModel.combinedReclaimableBytes)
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
            }
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - 2. Storage Trend History ("What Grew Since Last Scan")

    @ViewBuilder
    private var whatGrewSinceLastScanCard: some View {
        if let comp = viewModel.trendComparison {
            GlassBentoCard(cornerRadius: 20, padding: 15) {
                VStack(alignment: .leading, spacing: 11) {
                    HStack {
                        Label("What Grew Since Last Scan", systemImage: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()
                        let freeDelta = comp.freeSpaceDeltaBytes
                        Text(freeDelta >= 0
                             ? "+\(ByteFormatting.string(fromByteCount: freeDelta)) Free"
                             : "-\(ByteFormatting.string(fromByteCount: abs(freeDelta))) Free")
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
                            Text(delta.categoryName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.9))
                            Spacer()
                            Text(delta.formattedSignedDelta)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(delta.didGrow ? Color(red: 0.98, green: 0.62, blue: 0.26) : AuroraPalette.keeperEmerald)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(0.05)))
                    }

                    // Compact Free Space trend mini bar sparkline across recent scans
                    let points = Array(viewModel.trendSnapshots.suffix(5))
                    if points.count >= 2 {
                        let maxFree = max(1, points.map(\.freeBytes).max() ?? 1)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Free Space Trend (\(points.count) recent scans)")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(AuroraPalette.textMuted)

                            HStack(alignment: .bottom, spacing: 8) {
                                ForEach(points) { pt in
                                    let ratio = max(0.18, Double(pt.freeBytes) / Double(maxFree))
                                    VStack(spacing: 4) {
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(AppTab.health.accentGradient)
                                            .frame(height: CGFloat(34.0 * ratio))
                                        Text(ByteFormatting.string(fromByteCount: pt.freeBytes))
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

    // MARK: - 3. Unmasking iOS "System Data" & Known-Bug Detector

    private var systemDataExplainerCard: some View {
        let diag = viewModel.systemDataDiagnosis
        let components = SystemDataExplainer.components()
        let visibleComponents = showAllSystemDataComponents ? components : Array(components.prefix(3))

        return GlassBentoCard(
            cornerRadius: 20,
            padding: 15,
            tint: diag.isAnomalous ? Color.orange : AppTab.health.primaryAurora
        ) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Label("Unmasking iOS “System Data”", systemImage: "magnifyingglass.circle.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Text(diag.severity.badgeTitle)
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3.5)
                        .background(
                            Capsule().fill((diag.isAnomalous ? Color.orange : AuroraPalette.keeperEmerald).opacity(0.20))
                        )
                        .foregroundStyle(diag.isAnomalous ? .orange : AuroraPalette.keeperEmerald)
                }

                // Known iOS Storage-Bug Detector banner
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
                                Text("Open iOS Settings")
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

                // Plain-language named System Data buckets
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
                            Text(comp.scope.rawValue)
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
                        Text(showAllSystemDataComponents ? "Show Fewer Buckets" : "Show All 6 System Data Buckets")
                        Image(systemName: showAllSystemDataComponents ? "chevron.up" : "chevron.down")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppTab.health.secondaryAurora)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 4. Cleanup History, Recovery & Log Export (.txt)

    private var cleanupHistoryLauncherCard: some View {
        Button {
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
                        Text("Cleanup History, Recovery & Log (.txt)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("\(viewModel.cleanupEntries.count) batches · \(ByteFormatting.string(fromByteCount: viewModel.lifetimeReclaimedBytes)) reclaimed · 1-tap File Restore")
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

    // MARK: - 5. Scheduled Reminders, Low-Storage Alerts & Apple Shortcuts

    private var scheduleAndShortcutsCard: some View {
        GlassBentoCard(cornerRadius: 20, padding: 15) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Scan Reminders, Low-Storage Alerts & Shortcuts", systemImage: "bell.badge.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Scheduled Scan Reminder (Never deletes unattended)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))

                    HStack(spacing: 8) {
                        ForEach(ScanReminderCadence.allCases) { cadence in
                            let active = viewModel.scanReminderCadence == cadence
                            Button {
                                viewModel.updateReminderCadence(cadence)
                            } label: {
                                Text(cadence.rawValue)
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

                    Text(viewModel.scanReminderCadence.scheduleDescription)
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textMuted)
                }

                Divider().overlay(Color.white.opacity(0.10))

                VStack(alignment: .leading, spacing: 6) {
                    Text("Low-Storage Alert Threshold")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))

                    HStack(spacing: 7) {
                        ForEach(LowStorageAlertThreshold.allCases) { threshold in
                            let active = viewModel.lowStorageThreshold == threshold
                            Button {
                                viewModel.updateLowStorageThreshold(threshold)
                            } label: {
                                Text(threshold.rawValue)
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
                        Text("Apple Shortcuts, Action Button & Back Tap Ready")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Text("Built-in AppIntents actions: “Check iPhone Storage Health”, “Open Swipe Declutter”, and “Find Large Videos to Compress”.")
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }
            }
        }
    }

    // MARK: - 6. Thermal & Power Telemetry

    private var telemetryGrid: some View {
        let snap = viewModel.storageSnapshot
        return HStack(spacing: 12) {
            GlassBentoCard(cornerRadius: 18, padding: 14) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Image(systemName: "thermometer.medium")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppTab.health.primaryAurora)
                        Spacer()
                        Text(snap.thermalLevel.rawValue)
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTab.health.primaryAurora.opacity(0.18)))
                            .foregroundStyle(AppTab.health.primaryAurora)
                    }
                    Text("Thermal State")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(snap.thermalLevel.statusDescription)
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
                        Text(snap.isLowPowerModeEnabled ? "Low Power" : "Full Speed")
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTab.health.secondaryAurora.opacity(0.18)))
                            .foregroundStyle(AppTab.health.secondaryAurora)
                    }
                    Text("Power Budget")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(snap.isLowPowerModeEnabled
                         ? "Throttling perceptual batch concurrency to save battery"
                         : "Hardware POPCNT dHash running at full efficiency")
                        .font(.system(size: 11))
                        .foregroundStyle(AuroraPalette.textSecondary)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
