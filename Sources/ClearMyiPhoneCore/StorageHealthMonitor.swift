import Foundation

/// Reads real volume capacity, iOS purgeable cache headroom, thermal state, and Low Power Mode.
public enum StorageHealthMonitor {
    public static func currentSnapshot(probeURL: URL? = nil) -> StorageSnapshot {
        let targetURL = probeURL
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory())

        let keys: Set<URLResourceKey> = [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey,
            .volumeAvailableCapacityForOpportunisticUsageKey
        ]

        let values = try? targetURL.resourceValues(forKeys: keys)
        let total = Int64(values?.volumeTotalCapacity ?? 256_000_000_000)
        let fallbackAvail = Int64(values?.volumeAvailableCapacity ?? 40_000_000_000)
        let important = values?.volumeAvailableCapacityForImportantUsage ?? fallbackAvail
        let opportunistic = values?.volumeAvailableCapacityForOpportunisticUsage ?? min(important, fallbackAvail)

        let purgeable = max(Int64(0), important - opportunistic)
        let used = max(Int64(0), total - important)

        return StorageSnapshot(
            totalBytes: total,
            usedBytes: used,
            availableImportantBytes: important,
            availableOpportunisticBytes: opportunistic,
            purgeableSystemBytes: purgeable,
            thermalLevel: mapThermalState(ProcessInfo.processInfo.thermalState),
            isLowPowerModeEnabled: ProcessInfo.processInfo.isLowPowerModeEnabled
        )
    }

    public static func mapThermalState(_ state: ProcessInfo.ThermalState) -> ThermalLevel {
        switch state {
        case .nominal: return .nominal
        case .fair: return .fair
        case .serious: return .serious
        case .critical: return .critical
        @unknown default: return .nominal
        }
    }
}
