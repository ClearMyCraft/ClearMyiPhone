import CoreGraphics
import Foundation
import Photos
import UIKit
import ClearMyiPhoneCore

/// On-device PhotoKit scanner. Zero network access — every thumbnail, perceptual dHash, and Laplacian sharpness
/// calculation runs locally in memory and deletes exclusively through iOS's native Recently Deleted (30-day recovery).
public final class PhotoLibraryScanner: @unchecked Sendable {
    public static let shared = PhotoLibraryScanner()

    /// Upper bound per scan, newest first. The UI says so whenever the library is larger.
    public static let maxAssetsPerScan = 1800

    private let imageManager = PHCachingImageManager()
    private let thumbnailCache = NSCache<NSString, UIImage>()

    private init() {
        thumbnailCache.countLimit = 240
    }

    public func authorizationStatus() -> PHAuthorizationStatus {
        PHPhotoLibrary.authorizationStatus(for: .readWrite)
    }

    public func libraryAssetCount() -> Int {
        PHAsset.fetchAssets(with: nil).count
    }

    public func requestAuthorization() async -> PHAuthorizationStatus {
        await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }

    /// Scans the local Photo Library and emits progress callbacks `(fraction, currentIndex, totalCount)`.
    public func scanLocalLibrary(
        maxAssets: Int = PhotoLibraryScanner.maxAssetsPerScan,
        onProgress: @Sendable (Double, Int, Int) -> Void
    ) async -> [MediaCandidate] {
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        fetchOptions.fetchLimit = maxAssets

        let fetchResult = PHAsset.fetchAssets(with: fetchOptions)
        let total = fetchResult.count
        guard total > 0 else { return [] }

        var candidates: [MediaCandidate] = []
        candidates.reserveCapacity(total)

        for idx in 0..<total {
            let asset = fetchResult.object(at: idx)
            if idx.isMultiple(of: 20) || idx == total - 1 {
                let frac = Double(idx + 1) / Double(total)
                onProgress(frac, idx + 1, total)
            }

            let resources = PHAssetResource.assetResources(for: asset)
            let byteSize = Self.estimatedByteSize(asset: asset, resources: resources)
            let fileName = resources.first?.originalFilename ?? Self.fallbackTitle(for: asset)

            let isScreenshot = asset.mediaSubtypes.contains(.photoScreenshot)
            let isLive = asset.mediaSubtypes.contains(.photoLive)
            let isVideo = asset.mediaType == .video
            let isScreenRecording = isVideo && Self.looksLikeScreenRecording(asset: asset, filename: fileName)

            var dHash: UInt64 = 0
            var hasReliableHash = false
            var sharpness = 75.0

            if !isVideo {
                if let sample = await rasterizeSmallRGBA(for: asset, side: 48) {
                    hasReliableHash = true
                    dHash = PerceptualHasher.dHash(rgbaPixels: sample.rgba, width: sample.width, height: sample.height)
                    let luma = BlurAnalyzer.rgbaToLuminance(sample.rgba, width: sample.width, height: sample.height)
                    sharpness = BlurAnalyzer.sharpnessScore(luminance: luma, width: sample.width, height: sample.height)
                }
            }

            let primaryCategory: DeclutterCategory
            if isScreenshot || isScreenRecording {
                primaryCategory = .screenshots
            } else if isVideo {
                primaryCategory = .largeVideos
            } else if BlurAnalyzer.isBlurry(sharpnessScore: sharpness) {
                primaryCategory = .blurry
            } else if isLive {
                primaryCategory = .livePhotos
            } else {
                primaryCategory = .similarBursts
            }

            let subtitle = Self.buildSubtitle(
                asset: asset,
                isScreenshot: isScreenshot,
                isScreenRecording: isScreenRecording,
                isLive: isLive,
                sharpness: sharpness
            )

            candidates.append(
                MediaCandidate(
                    id: asset.localIdentifier,
                    title: fileName,
                    subtitle: subtitle,
                    category: primaryCategory,
                    byteSize: byteSize,
                    pixelWidth: asset.pixelWidth,
                    pixelHeight: asset.pixelHeight,
                    createdAt: asset.creationDate ?? Date(),
                    durationSeconds: isVideo ? asset.duration : nil,
                    dHash: dHash,
                    sharpnessScore: sharpness,
                    isScreenshot: isScreenshot,
                    isScreenRecording: isScreenRecording,
                    isLivePhoto: isLive,
                    isVideo: isVideo,
                    syntheticScene: nil,
                    hasReliableHash: hasReliableHash,
                    isFavorite: asset.isFavorite
                )
            )
        }

        return candidates
    }

    /// Invokes Apple's native confirmation sheet and moves approved assets to iOS Recently Deleted (30-day recovery).
    public func moveAssetsToRecentlyDeleted(localIdentifiers: [String]) async throws {
        guard !localIdentifiers.isEmpty else { return }
        let assets = PHAsset.fetchAssets(withLocalIdentifiers: localIdentifiers, options: nil)
        guard assets.count > 0 else { return }

        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets(assets)
        }
    }

    public func loadThumbnail(localIdentifier: String, targetSize: CGSize) async -> UIImage? {
        let cacheKey = "\(localIdentifier)-\(Int(targetSize.width))" as NSString
        if let cached = thumbnailCache.object(forKey: cacheKey) {
            return cached
        }

        let fetched = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil)
        guard let asset = fetched.firstObject else { return nil }

        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = false
        options.isSynchronous = false

        let image: UIImage? = await withCheckedContinuation { continuation in
            var resumed = false
            imageManager.requestImage(
                for: asset,
                targetSize: targetSize,
                contentMode: .aspectFill,
                options: options
            ) { img, info in
                let isDegraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false
                if !isDegraded && !resumed {
                    resumed = true
                    continuation.resume(returning: img)
                }
            }
        }

        if let image {
            thumbnailCache.setObject(image, forKey: cacheKey)
        }
        return image
    }

    private struct RGBASample: Sendable {
        let rgba: [UInt8]
        let width: Int
        let height: Int
    }

    private func rasterizeSmallRGBA(for asset: PHAsset, side: Int) async -> RGBASample? {
        let options = PHImageRequestOptions()
        options.deliveryMode = .fastFormat
        options.resizeMode = .exact
        options.isNetworkAccessAllowed = false
        options.isSynchronous = false

        let uiImage: UIImage? = await withCheckedContinuation { continuation in
            var didResume = false
            imageManager.requestImage(
                for: asset,
                targetSize: CGSize(width: side, height: side),
                contentMode: .aspectFill,
                options: options
            ) { image, _ in
                if !didResume {
                    didResume = true
                    continuation.resume(returning: image)
                }
            }
        }

        guard let cgImage = uiImage?.cgImage else { return nil }
        let w = side
        let h = side
        var buffer = [UInt8](repeating: 0, count: w * h * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue

        let ok = buffer.withUnsafeMutableBytes { ptr -> Bool in
            guard let base = ptr.baseAddress,
                  let ctx = CGContext(
                      data: base,
                      width: w,
                      height: h,
                      bitsPerComponent: 8,
                      bytesPerRow: w * 4,
                      space: colorSpace,
                      bitmapInfo: bitmapInfo
                  )
            else { return false }
            ctx.interpolationQuality = .medium
            ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        return ok ? RGBASample(rgba: buffer, width: w, height: h) : nil
    }

    private static func estimatedByteSize(asset: PHAsset, resources: [PHAssetResource]) -> Int64 {
        var total: Int64 = 0
        for res in resources {
            if let num = res.value(forKey: "fileSize") as? NSNumber {
                total += num.int64Value
            }
        }
        if total > 0 { return total }
        // Conservative fallback when PhotoKit metadata omits resource fileSize
        let pixels = Int64(asset.pixelWidth) * Int64(asset.pixelHeight)
        if asset.mediaType == .video {
            return max(15_000_000, Int64(asset.duration * 3_500_000))
        }
        return max(1_800_000, pixels / 3)
    }

    private static func looksLikeScreenRecording(asset: PHAsset, filename: String) -> Bool {
        let lower = filename.lowercased()
        if lower.contains("replay") || lower.contains("screenrecording") || lower.contains("rp_") {
            return true
        }
        let w = Double(min(asset.pixelWidth, asset.pixelHeight))
        let h = Double(max(asset.pixelWidth, asset.pixelHeight))
        guard w > 0 else { return false }
        let ratio = h / w
        // Modern iPhone portrait screen aspect ratio ~ 2.16 (e.g. 1179x2556, 1290x2796, 1206x2622)
        return ratio > 2.08 && ratio < 2.24
    }

    private static func fallbackTitle(for asset: PHAsset) -> String {
        if asset.mediaSubtypes.contains(.photoScreenshot) { return "iPhone Screenshot" }
        if asset.mediaType == .video { return "iPhone Video Clip" }
        if asset.mediaSubtypes.contains(.photoLive) { return "Live Photo Capture" }
        return "iPhone Photo"
    }

    private static func buildSubtitle(
        asset: PHAsset,
        isScreenshot: Bool,
        isScreenRecording: Bool,
        isLive: Bool,
        sharpness: Double
    ) -> String {
        if isScreenRecording {
            return "Screen Recording · \(asset.pixelWidth)×\(asset.pixelHeight)"
        }
        if isScreenshot {
            return "PNG Screenshot · \(asset.pixelWidth)×\(asset.pixelHeight)"
        }
        if asset.mediaType == .video {
            return "\(asset.pixelWidth)×\(asset.pixelHeight) · Video"
        }
        if BlurAnalyzer.isBlurry(sharpnessScore: sharpness) {
            return String(format: "Sharpness %.1f / 100 · Soft focus", sharpness)
        }
        if isLive {
            return "Live Photo · \(asset.pixelWidth)×\(asset.pixelHeight)"
        }
        return String(format: "%d×%d · Sharpness %.0f", asset.pixelWidth, asset.pixelHeight, sharpness)
    }
}
