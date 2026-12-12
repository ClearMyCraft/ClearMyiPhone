import SwiftUI
import ClearMyiPhoneCore

struct HealthTabView: View {
    @Bindable var viewModel: AppViewModel

    var body: some View {
        ZStack {
            AuroraBackgroundView(tab: .health)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 15) {
                    TopHeaderBar(
                        subtitle: "Volume Capacity, Purgeable Cache & Thermal Telemetry",
                        isDemoMode: viewModel.isDemoMode,
                        protectedCount: viewModel.protectedEntries.count,
                        onOpenVault: { viewModel.isVaultSheetPresented = true }
                    )

                    storageGaugeCard
                    reclaimPotentialCard
                    telemetryGrid
                    honestArchitectureCard
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
        }
    }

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

                // Segmented storage capacity bar: Active Used | iOS Purgeable Cache | Strictly Free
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
                        label: "Capacity",
                        value: ByteFormatting.string(fromByteCount: snap.totalBytes)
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

    private var reclaimPotentialCard: some View {
        GlassBentoCard(cornerRadius: 18, padding: 15) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AppTab.health.primaryAurora.opacity(0.18))
                        .frame(width: 42, height: 42)
                    Image(systemName: "arrow.up.right.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(AppTab.health.primaryAurora)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Total Reclaimable Headroom")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("\(ByteFormatting.string(fromByteCount: viewModel.totalReclaimableMediaBytes)) in Photos · \(ByteFormatting.string(fromByteCount: viewModel.totalFilesClutterBytes)) in Files")
                        .font(.system(size: 12))
                        .foregroundStyle(AuroraPalette.textSecondary)
                }

                Spacer()

                Text(ByteFormatting.string(fromByteCount: viewModel.combinedReclaimableBytes))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(AppTab.health.primaryAurora)
            }
        }
    }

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

    private var honestArchitectureCard: some View {
        GlassBentoCard(cornerRadius: 18, padding: 15) {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 7) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(AppTab.health.primaryAurora)
                    Text("What iOS Purgeable Cache Means")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                }

                Text("iOS sandboxes every app and manages APFS purgeable caches (iCloud photo derivatives, Safari & streaming buffers) automatically when storage is needed. ClearMyiPhone never makes fake “RAM booster” claims — it measures real APFS opportunistic vs. important capacity and reclaims real user-owned media & downloads.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(AuroraPalette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
