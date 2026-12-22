import AVFoundation
import Foundation
import Photos
import ClearMyiPhoneCore

public enum MediaOptimizerError: Error, LocalizedError {
    case assetNotFound
    case avAssetUnavailable
    case exportSessionUnavailable
    case exportFailed(String)
    case primaryPhotoResourceMissing
    case noSavings

    public func localizedDescription(in locale: AppLocale) -> String {
        switch self {
        case .assetNotFound:
            return AppLocalizer.string(.errorMediaAssetNotFound, locale: locale)
        case .avAssetUnavailable:
            return AppLocalizer.string(.errorMediaAVAssetUnavailable, locale: locale)
        case .exportSessionUnavailable:
            return AppLocalizer.string(.errorMediaExportSessionUnavailable, locale: locale)
        case .exportFailed(let msg):
            return AppLocalizer.format(.errorMediaExportFailed, locale: locale, msg)
        case .primaryPhotoResourceMissing:
            return AppLocalizer.string(.errorMediaStillResourceMissing, locale: locale)
        case .noSavings:
            return AppLocalizer.string(.errorMediaNoSavings, locale: locale)
        }
    }

    public var errorDescription: String? {
        localizedDescription(in: AppLocalizer.currentSavedOrSystemLocale())
    }
}

/// Executes on-device hardware HEVC video compression (`AVAssetExportSession`), ImageIO oversized photo squeezing,
/// and Live Photo -> Still image extraction (`PHAssetResourceManager`) while preserving `creationDate` and `location`.
public final class MediaOptimizerService: @unchecked Sendable {
    public static let shared = MediaOptimizerService()
    private init() {}

    /// Compresses a local video `PHAsset` using hardware HEVC, saves the compressed clip to `PhotoKit`
    /// preserving `creationDate` and `location`, and returns actual before/after byte metrics.
    public func compressVideo(
        candidate: MediaCandidate,
        preset: VideoCompressionPreset
    ) async throws -> MediaOptimizationOutcome {
        let fetched = PHAsset.fetchAssets(withLocalIdentifiers: [candidate.id], options: nil)
        guard let phAsset = fetched.firstObject else {
            throw MediaOptimizerError.assetNotFound
        }

        let avAssetBox = try await requestLocalAVAsset(for: phAsset)
        let avAsset = avAssetBox.asset

        let preferredPreset: String
        let fallbackPreset: String
        switch preset {
        case .hevc1080pBalanced:
            preferredPreset = AVAssetExportPresetHEVC1920x1080
            fallbackPreset = AVAssetExportPreset1920x1080
        case .hevc4KHighEfficiency:
            preferredPreset = AVAssetExportPresetHEVCHighestQuality
            fallbackPreset = AVAssetExportPresetHighestQuality
        }

        let isPreferredCompatible = await AVAssetExportSession.compatibility(
            ofExportPreset: preferredPreset,
            with: avAsset,
            outputFileType: .mov
        )
        let chosenPreset = isPreferredCompatible ? preferredPreset : fallbackPreset

        guard let exportSession = AVAssetExportSession(asset: avAsset, presetName: chosenPreset) else {
            throw MediaOptimizerError.exportSessionUnavailable
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhone-HEVC-\(UUID().uuidString).mov")
        try? FileManager.default.removeItem(at: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        exportSession.shouldOptimizeForNetworkUse = true
        let outputType: AVFileType = exportSession.supportedFileTypes.contains(.mov) ? .mov : .mp4

        if #available(iOS 18.0, *) {
            try await exportSession.export(to: tempURL, as: outputType)
        } else {
            exportSession.outputURL = tempURL
            exportSession.outputFileType = outputType
            let box = LegacyExportSessionBox(session: exportSession)
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                box.session.exportAsynchronously {
                    switch box.session.status {
                    case .completed:
                        continuation.resume()
                    case .failed, .cancelled:
                        continuation.resume(throwing: box.session.error ?? MediaOptimizerError.exportFailed("Export cancelled or failed"))
                    default:
                        continuation.resume(throwing: MediaOptimizerError.exportFailed("Unexpected export status"))
                    }
                }
            }
        }

        let values = try tempURL.resourceValues(forKeys: [.fileSizeKey])
        let afterBytes = Int64(values.fileSize ?? 0)
        // An already efficient clip can come out larger. Stop here so the original is never swapped for it.
        guard afterBytes > 0, afterBytes < candidate.byteSize else {
            throw MediaOptimizerError.noSavings
        }

        let originalDate = phAsset.creationDate
        let originalLocation = phAsset.location
        let placeholderBox = SendableStringBox()

        try await PHPhotoLibrary.shared().performChanges {
            let creation = PHAssetCreationRequest.forAsset()
            creation.creationDate = originalDate
            creation.location = originalLocation
            creation.addResource(with: .video, fileURL: tempURL, options: nil)
            placeholderBox.value = creation.placeholderForCreatedAsset?.localIdentifier
        }

        return MediaOptimizationOutcome(
            id: candidate.id,
            title: candidate.title,
            beforeBytes: candidate.byteSize,
            afterBytes: afterBytes,
            createdAssetIdentifier: placeholderBox.value
        )
    }

    /// Extracts the full-resolution crisp still image resource from a Live Photo `PHAsset`, imports it as a standalone
    /// still photo preserving `creationDate` and `location`, and returns before/after byte metrics.
    public func extractStillFromLivePhoto(candidate: MediaCandidate) async throws -> MediaOptimizationOutcome {
        let fetched = PHAsset.fetchAssets(withLocalIdentifiers: [candidate.id], options: nil)
        guard let phAsset = fetched.firstObject else {
            throw MediaOptimizerError.assetNotFound
        }

        let resources = PHAssetResource.assetResources(for: phAsset)
        guard let photoResource = resources.first(where: { $0.type == .fullSizePhoto })
            ?? resources.first(where: { $0.type == .photo })
        else {
            throw MediaOptimizerError.primaryPhotoResourceMissing
        }

        let ext = (photoResource.originalFilename as NSString).pathExtension
        let safeExt = ext.isEmpty ? "heic" : ext
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhone-Still-\(UUID().uuidString).\(safeExt)")
        try? FileManager.default.removeItem(at: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let reqOptions = PHAssetResourceRequestOptions()
        reqOptions.isNetworkAccessAllowed = false

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHAssetResourceManager.default().writeData(
                for: photoResource,
                toFile: tempURL,
                options: reqOptions
            ) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }

        let values = try tempURL.resourceValues(forKeys: [.fileSizeKey])
        let afterBytes = Int64(values.fileSize ?? 0)

        let originalDate = phAsset.creationDate
        let originalLocation = phAsset.location
        let placeholderBox = SendableStringBox()

        try await PHPhotoLibrary.shared().performChanges {
            let creation = PHAssetCreationRequest.forAsset()
            creation.creationDate = originalDate
            creation.location = originalLocation
            creation.addResource(with: .photo, fileURL: tempURL, options: nil)
            placeholderBox.value = creation.placeholderForCreatedAsset?.localIdentifier
        }

        return MediaOptimizationOutcome(
            id: candidate.id,
            title: candidate.title,
            beforeBytes: candidate.byteSize,
            afterBytes: afterBytes > 0 ? afterBytes : MediaOptimizerEngine.estimateLivePhotoStillConversion(for: candidate).estimatedAfterBytes,
            createdAssetIdentifier: placeholderBox.value
        )
    }

    /// Squeezes an oversized > 4 MB photo or screenshot `PHAsset` locally via `ImageIO` (`ImageSqueezer`),
    /// imports the space-efficient HEIC/JPEG copy preserving `creationDate` and `location`, and returns byte metrics.
    public func squeezePhoto(
        candidate: MediaCandidate,
        preset: ImageSqueezePreset
    ) async throws -> MediaOptimizationOutcome {
        let fetched = PHAsset.fetchAssets(withLocalIdentifiers: [candidate.id], options: nil)
        guard let phAsset = fetched.firstObject else {
            throw MediaOptimizerError.assetNotFound
        }

        let resources = PHAssetResource.assetResources(for: phAsset)
        guard let photoResource = resources.first(where: { $0.type == .fullSizePhoto })
            ?? resources.first(where: { $0.type == .photo })
        else {
            throw MediaOptimizerError.primaryPhotoResourceMissing
        }

        let sourceExt = (photoResource.originalFilename as NSString).pathExtension
        let safeSourceExt = sourceExt.isEmpty ? "png" : sourceExt
        let rawTempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhone-RawPhoto-\(UUID().uuidString).\(safeSourceExt)")
        try? FileManager.default.removeItem(at: rawTempURL)
        defer { try? FileManager.default.removeItem(at: rawTempURL) }

        let reqOptions = PHAssetResourceRequestOptions()
        reqOptions.isNetworkAccessAllowed = false

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHAssetResourceManager.default().writeData(
                for: photoResource,
                toFile: rawTempURL,
                options: reqOptions
            ) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }

        let rawData = try Data(contentsOf: rawTempURL)
        let squeezed = try ImageSqueezer.squeezeImageData(data: rawData, preset: preset)

        let outTempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhone-Squeezed-\(UUID().uuidString).\(squeezed.suggestedFileExtension)")
        try? FileManager.default.removeItem(at: outTempURL)
        defer { try? FileManager.default.removeItem(at: outTempURL) }
        try squeezed.data.write(to: outTempURL, options: [.atomic])

        let originalDate = phAsset.creationDate
        let originalLocation = phAsset.location
        let placeholderBox = SendableStringBox()

        try await PHPhotoLibrary.shared().performChanges {
            let creation = PHAssetCreationRequest.forAsset()
            creation.creationDate = originalDate
            creation.location = originalLocation
            creation.addResource(with: .photo, fileURL: outTempURL, options: nil)
            placeholderBox.value = creation.placeholderForCreatedAsset?.localIdentifier
        }

        return MediaOptimizationOutcome(
            id: candidate.id,
            title: candidate.title,
            beforeBytes: max(candidate.byteSize, squeezed.beforeBytes),
            afterBytes: squeezed.afterBytes,
            createdAssetIdentifier: placeholderBox.value
        )
    }

    private func requestLocalAVAsset(for asset: PHAsset) async throws -> UncheckedAVAssetBox {
        let options = PHVideoRequestOptions()
        options.isNetworkAccessAllowed = false
        options.deliveryMode = .highQualityFormat

        return try await withCheckedThrowingContinuation { continuation in
            var resumed = false
            PHImageManager.default().requestAVAsset(forVideo: asset, options: options) { avAsset, _, _ in
                guard !resumed else { return }
                resumed = true
                if let avAsset {
                    continuation.resume(returning: UncheckedAVAssetBox(asset: avAsset))
                } else {
                    continuation.resume(throwing: MediaOptimizerError.avAssetUnavailable)
                }
            }
        }
    }
}

private struct UncheckedAVAssetBox: @unchecked Sendable {
    let asset: AVAsset
}

private final class SendableStringBox: @unchecked Sendable {
    var value: String?
}

private final class LegacyExportSessionBox: @unchecked Sendable {
    let session: AVAssetExportSession
    init(session: AVAssetExportSession) { self.session = session }
}
