import Foundation

public enum VideoCompressionPreset: String, CaseIterable, Codable, Sendable, Identifiable {
    case hevc1080pBalanced
    case hevc4KHighEfficiency

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .hevc1080pBalanced: return "1080p HEVC Balanced"
        case .hevc4KHighEfficiency: return "4K HEVC High Efficiency"
        }
    }

    public var subtitle: String {
        switch self {
        case .hevc1080pBalanced:
            return "Hardware H.265 1080p · Best savings (60–78% smaller)"
        case .hevc4KHighEfficiency:
            return "Hardware H.265 4K · Preserves full UHD detail (48–62% smaller)"
        }
    }
}

public struct CompressionSavingsEstimate: Hashable, Sendable {
    public let candidateID: String
    public let beforeBytes: Int64
    public let estimatedAfterBytes: Int64
    public let savedBytes: Int64
    public let savingsPercent: Int

    public init(
        candidateID: String,
        beforeBytes: Int64,
        estimatedAfterBytes: Int64
    ) {
        self.candidateID = candidateID
        self.beforeBytes = max(0, beforeBytes)
        let clampedAfter = min(max(0, estimatedAfterBytes), max(0, beforeBytes))
        self.estimatedAfterBytes = clampedAfter
        self.savedBytes = max(0, self.beforeBytes - clampedAfter)
        if self.beforeBytes > 0 {
            self.savingsPercent = Int(((Double(self.savedBytes) / Double(self.beforeBytes)) * 100.0).rounded())
        } else {
            self.savingsPercent = 0
        }
    }
}

public struct MediaOptimizationOutcome: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let beforeBytes: Int64
    public let afterBytes: Int64
    public let createdAssetIdentifier: String?

    public init(
        id: String,
        title: String,
        beforeBytes: Int64,
        afterBytes: Int64,
        createdAssetIdentifier: String? = nil
    ) {
        self.id = id
        self.title = title
        self.beforeBytes = beforeBytes
        self.afterBytes = afterBytes
        self.createdAssetIdentifier = createdAssetIdentifier
    }

    public var savedBytes: Int64 {
        max(0, beforeBytes - afterBytes)
    }

    public var savingsPercent: Int {
        guard beforeBytes > 0 else { return 0 }
        return Int(((Double(savedBytes) / Double(beforeBytes)) * 100.0).rounded())
    }
}

/// Estimates & tracks hardware HEVC video compression and Live Photo -> Crisp Still extraction savings.
public enum MediaOptimizerEngine {
    /// Estimates hardware HEVC output size based on source resolution, duration, and current bitrate.
    public static func estimateVideoCompression(
        for video: MediaCandidate,
        preset: VideoCompressionPreset
    ) -> CompressionSavingsEstimate {
        let before = max(Int64(1), video.byteSize)
        let maxSide = max(video.pixelWidth, video.pixelHeight)
        let is4KOrHigher = maxSide >= 3000

        // Compute effective MB/sec to detect ProRes / ultra-high-bitrate 4K60 streams
        let duration = max(1.0, video.durationSeconds ?? 60.0)
        let bytesPerSecond = Double(before) / duration
        let isHighBitrate = bytesPerSecond > 10_000_000 // > 80 Mbps

        let retentionRatio: Double
        switch preset {
        case .hevc1080pBalanced:
            if is4KOrHigher && isHighBitrate {
                retentionRatio = 0.24 // ~76% savings
            } else if is4KOrHigher {
                retentionRatio = 0.32 // ~68% savings
            } else {
                retentionRatio = 0.46 // ~54% savings
            }
        case .hevc4KHighEfficiency:
            if is4KOrHigher && isHighBitrate {
                retentionRatio = 0.38 // ~62% savings
            } else if is4KOrHigher {
                retentionRatio = 0.46 // ~54% savings
            } else {
                retentionRatio = 0.50 // ~50% savings
            }
        }

        let estimatedAfter = Int64((Double(before) * retentionRatio).rounded())
        return CompressionSavingsEstimate(
            candidateID: video.id,
            beforeBytes: before,
            estimatedAfterBytes: estimatedAfter
        )
    }

    /// Estimates savings from extracting the full-resolution crisp HEIC/JPEG still from a Live Photo
    /// and moving the heavy paired motion-video bundle to iOS Recently Deleted.
    public static func estimateLivePhotoStillConversion(
        for livePhoto: MediaCandidate
    ) -> CompressionSavingsEstimate {
        let before = max(Int64(1), livePhoto.byteSize)
        // Full-res still photo typically occupies ~32% of a Live Photo + 3s HEVC motion bundle
        let stillBytes = Int64((Double(before) * 0.32).rounded())
        return CompressionSavingsEstimate(
            candidateID: livePhoto.id,
            beforeBytes: before,
            estimatedAfterBytes: stillBytes
        )
    }

    public static func totalEstimatedVideoSavings(
        videos: [MediaCandidate],
        preset: VideoCompressionPreset
    ) -> Int64 {
        videos.reduce(0) { $0 + estimateVideoCompression(for: $1, preset: preset).savedBytes }
    }

    public static func totalEstimatedLivePhotoSavings(
        livePhotos: [MediaCandidate]
    ) -> Int64 {
        livePhotos.reduce(0) { $0 + estimateLivePhotoStillConversion(for: $1).savedBytes }
    }
}
