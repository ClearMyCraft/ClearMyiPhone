import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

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

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .hevc1080pBalanced: return AppLocalizer.string(.presetHevc1080Title, locale: locale)
        case .hevc4KHighEfficiency: return AppLocalizer.string(.presetHevc4KTitle, locale: locale)
        }
    }

    public func localizedSubtitle(in locale: AppLocale) -> String {
        switch self {
        case .hevc1080pBalanced: return AppLocalizer.string(.presetHevc1080Subtitle, locale: locale)
        case .hevc4KHighEfficiency: return AppLocalizer.string(.presetHevc4KSubtitle, locale: locale)
        }
    }
}

public enum ImageSqueezePreset: String, CaseIterable, Codable, Sendable, Identifiable {
    case visuallyLosslessHEIC
    case balancedCompactHEIC
    case universalJPEG

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .visuallyLosslessHEIC: return "Visually Lossless HEIC"
        case .balancedCompactHEIC: return "Compact High-Efficiency HEIC"
        case .universalJPEG: return "Universal Compatible JPEG"
        }
    }

    public var subtitle: String {
        switch self {
        case .visuallyLosslessHEIC:
            return "ImageIO HEIC q0.86 · Full pixels, 55–85% smaller than PNG/TIFF"
        case .balancedCompactHEIC:
            return "ImageIO HEIC q0.74 · Maximum storage savings (65–90% smaller)"
        case .universalJPEG:
            return "ImageIO JPEG q0.82 · Preserves full dimensions everywhere"
        }
    }

    public var compressionQuality: Double {
        switch self {
        case .visuallyLosslessHEIC: return 0.86
        case .balancedCompactHEIC: return 0.74
        case .universalJPEG: return 0.82
        }
    }

    public var prefersHEIC: Bool {
        switch self {
        case .visuallyLosslessHEIC, .balancedCompactHEIC:
            return true
        case .universalJPEG:
            return false
        }
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .visuallyLosslessHEIC: return AppLocalizer.string(.presetPhotoLosslessHEICTitle, locale: locale)
        case .balancedCompactHEIC: return AppLocalizer.string(.presetPhotoCompactHEICTitle, locale: locale)
        case .universalJPEG: return AppLocalizer.string(.presetPhotoUniversalJPEGTitle, locale: locale)
        }
    }

    public func localizedSubtitle(in locale: AppLocale) -> String {
        switch self {
        case .visuallyLosslessHEIC: return AppLocalizer.string(.presetPhotoLosslessHEICSubtitle, locale: locale)
        case .balancedCompactHEIC: return AppLocalizer.string(.presetPhotoCompactHEICSubtitle, locale: locale)
        case .universalJPEG: return AppLocalizer.string(.presetPhotoUniversalJPEGSubtitle, locale: locale)
        }
    }
}

public struct ImageSqueezeResult: Sendable, Equatable {
    public let data: Data
    public let outputUTType: String
    public let suggestedFileExtension: String
    public let beforeBytes: Int64
    public let afterBytes: Int64
    public let pixelWidth: Int
    public let pixelHeight: Int

    public init(
        data: Data,
        outputUTType: String,
        suggestedFileExtension: String,
        beforeBytes: Int64,
        afterBytes: Int64,
        pixelWidth: Int,
        pixelHeight: Int
    ) {
        self.data = data
        self.outputUTType = outputUTType
        self.suggestedFileExtension = suggestedFileExtension
        self.beforeBytes = max(0, beforeBytes)
        self.afterBytes = max(0, afterBytes)
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
    }

    public var savedBytes: Int64 {
        max(0, beforeBytes - afterBytes)
    }

    public var savingsPercent: Int {
        guard beforeBytes > 0 else { return 0 }
        return Int(((Double(savedBytes) / Double(beforeBytes)) * 100.0).rounded())
    }
}

public enum ImageSqueezerError: Error, LocalizedError, Sendable, Equatable {
    case unreadableImageSource
    case destinationCreationFailed
    case encodeFailed
    case alreadyOptimal(beforeBytes: Int64, candidateAfterBytes: Int64)

    public func localizedDescription(in locale: AppLocale) -> String {
        switch self {
        case .unreadableImageSource:
            return AppLocalizer.string(.errorImageUnreadable, locale: locale)
        case .destinationCreationFailed:
            return AppLocalizer.string(.errorImageDestinationFailed, locale: locale)
        case .encodeFailed:
            return AppLocalizer.string(.errorImageEncodeFailed, locale: locale)
        case .alreadyOptimal:
            return AppLocalizer.string(.errorImageAlreadyOptimal, locale: locale)
        }
    }

    public var errorDescription: String? {
        localizedDescription(in: AppLocalizer.currentSavedOrSystemLocale())
    }
}

/// On-device ImageIO compressor for > 4 MB oversized PNG/TIFF/BMP/HEIC/JPEG photos, screenshots, and `On My iPhone` files.
public enum ImageSqueezer {
    /// Default 4 MB threshold above which still photos, screenshots, and local image files are flagged for squeezing.
    public static let defaultOversizedPhotoMinBytes: Int64 = 4_000_000

    public static let supportedImageExtensions: Set<String> = [
        "png", "tiff", "tif", "bmp", "heic", "heif", "jpg", "jpeg", "dng", "raw"
    ]

    public static func isSupportedImageExtension(_ ext: String) -> Bool {
        supportedImageExtensions.contains(ext.trimmingCharacters(in: CharacterSet(charactersIn: ".")).lowercased())
    }

    public static func isCompressibleImageFile(
        url: URL,
        byteSize: Int64,
        minimumBytes: Int64 = defaultOversizedPhotoMinBytes
    ) -> Bool {
        byteSize > minimumBytes && isSupportedImageExtension(url.pathExtension)
    }

    public static func isEligiblePhotoCandidate(
        _ candidate: MediaCandidate,
        minimumBytes: Int64 = defaultOversizedPhotoMinBytes
    ) -> Bool {
        !candidate.isVideo &&
        !candidate.isScreenRecording &&
        !candidate.isLivePhoto &&
        candidate.byteSize > minimumBytes
    }

    /// Detects > 4 MB non-video still photos and uncompressed PNG screenshots eligible for ImageIO squeezing.
    public static func detectOversizedPhotos(
        in candidates: [MediaCandidate],
        protectedIDs: Set<String> = [],
        minimumBytes: Int64 = defaultOversizedPhotoMinBytes
    ) -> [MediaCandidate] {
        candidates
            .filter { !protectedIDs.contains($0.id) && isEligiblePhotoCandidate($0, minimumBytes: minimumBytes) }
            .sorted { lhs, rhs in
                if lhs.byteSize != rhs.byteSize {
                    return lhs.byteSize > rhs.byteSize
                }
                return lhs.id < rhs.id
            }
    }

    public static func estimatePhotoSqueeze(
        for candidate: MediaCandidate,
        preset: ImageSqueezePreset
    ) -> CompressionSavingsEstimate {
        let before = max(Int64(1), candidate.byteSize)
        let descriptor = "\(candidate.title) \(candidate.subtitle)".lowercased()
        let isUncompressedOrRAW =
            candidate.isScreenshot ||
            descriptor.contains("png") ||
            descriptor.contains("tiff") ||
            descriptor.contains("bmp") ||
            descriptor.contains("proraw") ||
            descriptor.contains("raw")

        let retention: Double
        switch (isUncompressedOrRAW, preset) {
        case (true, .visuallyLosslessHEIC):
            retention = 0.18
        case (true, .balancedCompactHEIC):
            retention = 0.13
        case (true, .universalJPEG):
            retention = 0.23
        case (false, .visuallyLosslessHEIC):
            retention = 0.48
        case (false, .balancedCompactHEIC):
            retention = 0.36
        case (false, .universalJPEG):
            retention = 0.52
        }

        let estimatedAfter = Int64((Double(before) * retention).rounded())
        return CompressionSavingsEstimate(
            candidateID: candidate.id,
            beforeBytes: before,
            estimatedAfterBytes: estimatedAfter
        )
    }

    public static func estimateFileSqueeze(
        for item: FileClutterItem,
        preset: ImageSqueezePreset
    ) -> CompressionSavingsEstimate {
        let before = max(Int64(1), item.byteSize)
        let ext = item.url.pathExtension.lowercased()
        let isUncompressed = ["png", "tiff", "tif", "bmp", "dng", "raw"].contains(ext)

        let retention: Double
        switch (isUncompressed, preset) {
        case (true, .visuallyLosslessHEIC):
            retention = 0.17
        case (true, .balancedCompactHEIC):
            retention = 0.12
        case (true, .universalJPEG):
            retention = 0.22
        case (false, .visuallyLosslessHEIC):
            retention = 0.48
        case (false, .balancedCompactHEIC):
            retention = 0.36
        case (false, .universalJPEG):
            retention = 0.52
        }

        let estimatedAfter = Int64((Double(before) * retention).rounded())
        return CompressionSavingsEstimate(
            candidateID: item.id,
            beforeBytes: before,
            estimatedAfterBytes: estimatedAfter
        )
    }

    public static func totalEstimatedPhotoSavings(
        photos: [MediaCandidate],
        preset: ImageSqueezePreset
    ) -> Int64 {
        photos.reduce(0) { $0 + estimatePhotoSqueeze(for: $1, preset: preset).savedBytes }
    }

    public static func totalEstimatedImageFileSavings(
        files: [FileClutterItem],
        preset: ImageSqueezePreset
    ) -> Int64 {
        files.filter(\.isCompressibleImage).reduce(0) { $0 + estimateFileSqueeze(for: $1, preset: preset).savedBytes }
    }

    /// Squeezes an image buffer (`PNG`, `BMP`, `TIFF`, `JPEG`, `HEIC`) via `ImageIO` into space-efficient HEIC/JPEG
    /// while preserving exact pixel dimensions (`pixelWidth × pixelHeight`) and capture metadata.
    public static func squeezeImageData(
        data: Data,
        preset: ImageSqueezePreset = .visuallyLosslessHEIC
    ) throws -> ImageSqueezeResult {
        guard !data.isEmpty,
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            throw ImageSqueezerError.unreadableImageSource
        }

        let beforeBytes = Int64(data.count)
        let sourceProps = (CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]) ?? [:]
        let originalWidth = cgImage.width
        let originalHeight = cgImage.height

        let supportedTypes = Set((CGImageDestinationCopyTypeIdentifiers() as? [String]) ?? [])
        var candidateTypes: [String] = []
        if preset.prefersHEIC && supportedTypes.contains(UTType.heic.identifier) {
            candidateTypes.append(UTType.heic.identifier)
        }
        if supportedTypes.contains(UTType.jpeg.identifier) || candidateTypes.isEmpty {
            candidateTypes.append(UTType.jpeg.identifier)
        }

        let qualitySchedule: [Double] = [
            preset.compressionQuality,
            max(0.56, preset.compressionQuality - 0.18)
        ]

        var smallestCandidate: (data: Data, utType: String)?

        // Pass 1: Direct CGImage encode; Pass 2: Normalized 8-bit sRGB bitmap fallback (handles 16-bit PNG/TIFF & 32-bit BMP)
        let normalizedFallback = normalizeTo8BitSRGB(cgImage: cgImage)
        let imageVariants: [CGImage] = {
            if cgImage.bitsPerComponent > 8, let norm = normalizedFallback {
                return [norm, cgImage]
            }
            if let norm = normalizedFallback {
                return [cgImage, norm]
            }
            return [cgImage]
        }()

        for quality in qualitySchedule {
            for targetType in candidateTypes {
                for variant in imageVariants {
                    if let encoded = encode(
                        cgImage: variant,
                        utType: targetType,
                        quality: quality,
                        sourceProperties: sourceProps
                    ), !encoded.isEmpty {
                        if smallestCandidate == nil || encoded.count < smallestCandidate!.data.count {
                            smallestCandidate = (encoded, targetType)
                        }
                        if Int64(encoded.count) < beforeBytes {
                            let dims = decodedDimensions(of: encoded) ?? (originalWidth, originalHeight)
                            let ext = targetType == UTType.heic.identifier ? "heic" : "jpg"
                            return ImageSqueezeResult(
                                data: encoded,
                                outputUTType: targetType,
                                suggestedFileExtension: ext,
                                beforeBytes: beforeBytes,
                                afterBytes: Int64(encoded.count),
                                pixelWidth: dims.0,
                                pixelHeight: dims.1
                            )
                        }
                    }
                }
            }
        }

        if let smallestCandidate {
            throw ImageSqueezerError.alreadyOptimal(
                beforeBytes: beforeBytes,
                candidateAfterBytes: Int64(smallestCandidate.data.count)
            )
        }
        throw ImageSqueezerError.encodeFailed
    }

    /// Squeezes an `On My iPhone` image file on disk via `ImageIO`.
    ///
    /// With a `historyStore`, the original moves into the local Recovery Quarantine for 1-tap restoration.
    /// Without one, the original is left exactly as it was and the smaller copy is saved next to it.
    public static func squeezeImageFile(
        at sourceURL: URL,
        preset: ImageSqueezePreset = .visuallyLosslessHEIC,
        historyStore: CleanupHistoryStore? = nil,
        timestamp: Date = Date()
    ) throws -> (result: ImageSqueezeResult, outputURL: URL, historyEntry: CleanupHistoryEntry?) {
        let stdSource = sourceURL.standardizedFileURL
        let rawData = try Data(contentsOf: stdSource)
        let result = try squeezeImageData(data: rawData, preset: preset)

        let parentDir = stdSource.deletingLastPathComponent()
        let baseName = stdSource.deletingPathExtension().lastPathComponent
        var targetURL = parentDir
            .appendingPathComponent(baseName)
            .appendingPathExtension(result.suggestedFileExtension)
            .standardizedFileURL

        let replacesOriginalInPlace = targetURL.path == stdSource.path && historyStore != nil
        var attempt = 1
        while !replacesOriginalInPlace && FileManager.default.fileExists(atPath: targetURL.path) {
            let suffix = attempt == 1 ? "-squeezed" : "-squeezed-\(attempt)"
            targetURL = parentDir
                .appendingPathComponent(baseName + suffix)
                .appendingPathExtension(result.suggestedFileExtension)
                .standardizedFileURL
            attempt += 1
        }

        let displayLabel = "\(stdSource.lastPathComponent) (\(ByteFormatting.string(fromByteCount: result.beforeBytes)) → \(ByteFormatting.string(fromByteCount: result.afterBytes)))"

        if let historyStore {
            if targetURL.path == stdSource.path {
                let stagingURL = parentDir.appendingPathComponent(".clearmyiphone-squeeze-\(UUID().uuidString.prefix(8)).tmp")
                try result.data.write(to: stagingURL, options: [.atomic])
                guard let entry = historyStore.quarantineSqueezedFile(
                    sourceURL: stdSource,
                    displayLabel: displayLabel,
                    beforeBytes: result.beforeBytes,
                    afterBytes: result.afterBytes,
                    generatedReplacementPath: targetURL.path,
                    timestamp: timestamp
                ) else {
                    try? FileManager.default.removeItem(at: stagingURL)
                    throw CocoaError(.fileWriteNoPermission)
                }
                try FileManager.default.moveItem(at: stagingURL, to: targetURL)
                return (result, targetURL, entry)
            } else {
                try result.data.write(to: targetURL, options: [.atomic])
                let entry = historyStore.quarantineSqueezedFile(
                    sourceURL: stdSource,
                    displayLabel: displayLabel,
                    beforeBytes: result.beforeBytes,
                    afterBytes: result.afterBytes,
                    generatedReplacementPath: targetURL.path,
                    timestamp: timestamp
                )
                return (result, targetURL, entry)
            }
        } else {
            try result.data.write(to: targetURL, options: [.atomic])
            return (result, targetURL, nil)
        }
    }

    private static func encode(
        cgImage: CGImage,
        utType: String,
        quality: Double,
        sourceProperties: [CFString: Any]
    ) -> Data? {
        let outData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            outData as CFMutableData,
            utType as CFString,
            1,
            nil
        ) else {
            return nil
        }

        var props: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: quality
        ]
        if let orientation = sourceProperties[kCGImagePropertyOrientation] {
            props[kCGImagePropertyOrientation] = orientation
        }
        if let exif = sourceProperties[kCGImagePropertyExifDictionary] {
            props[kCGImagePropertyExifDictionary] = exif
        }
        if let gps = sourceProperties[kCGImagePropertyGPSDictionary] {
            props[kCGImagePropertyGPSDictionary] = gps
        }
        if let tiff = sourceProperties[kCGImagePropertyTIFFDictionary] {
            props[kCGImagePropertyTIFFDictionary] = tiff
        }

        CGImageDestinationAddImage(destination, cgImage, props as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            return nil
        }
        return outData as Data
    }

    private static func normalizeTo8BitSRGB(cgImage: CGImage) -> CGImage? {
        let width = cgImage.width
        let height = cgImage.height
        guard width > 0, height > 0,
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                  data: nil,
                  width: width,
                  height: height,
                  bitsPerComponent: 8,
                  bytesPerRow: width * 4,
                  space: colorSpace,
                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
              )
        else {
            return nil
        }
        ctx.interpolationQuality = .high
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return ctx.makeImage()
    }

    private static func decodedDimensions(of data: Data) -> (Int, Int)? {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil),
              let img = CGImageSourceCreateImageAtIndex(src, 0, nil)
        else {
            return nil
        }
        return (img.width, img.height)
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

/// Estimates & tracks hardware HEVC video compression, ImageIO oversized photo squeezing, and Live Photo -> Still extraction savings.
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

    public static func totalEstimatedPhotoSqueezeSavings(
        photos: [MediaCandidate],
        preset: ImageSqueezePreset
    ) -> Int64 {
        ImageSqueezer.totalEstimatedPhotoSavings(photos: photos, preset: preset)
    }

    public static func totalEstimatedLivePhotoSavings(
        livePhotos: [MediaCandidate]
    ) -> Int64 {
        livePhotos.reduce(0) { $0 + estimateLivePhotoStillConversion(for: $1).savedBytes }
    }
}
