import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import ClearMyiPhoneCore

@Suite("ClearMyiPhone v0.2.0 6-Language Localization & ImageIO Photo Squeezer")
struct ClearMyiPhoneWave3LocalizationAndSqueezerTests {

    @Test("All 6 locales (en, es, de, fr, ja, zh-Hans) have complete non-empty translations for every key without fallback holes")
    func sixLocaleTranslationCompleteness() {
        #expect(AppLocale.allCases.map(\.rawValue) == ["en", "es", "de", "fr", "ja", "zh-Hans"])
        #expect(AppLocale.allCases.map(\.nativeDisplayName) == [
            "English", "Español", "Deutsch", "Français", "日本語", "简体中文"
        ])

        let allKeys = L10nKey.allCases
        #expect(allKeys.count >= 130)

        for locale in AppLocale.allCases {
            let table = AppLocalizer.translationTable[locale]
            #expect(table != nil)
            #expect(table?.count == allKeys.count)

            for key in allKeys {
                #expect(
                    AppLocalizer.hasExplicitTranslation(for: key, locale: locale),
                    "Missing explicit translation for \(key.rawValue) in \(locale.rawValue)"
                )
                let rendered = AppLocalizer.string(key, locale: locale)
                #expect(!rendered.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            // Domain model localized helpers must all produce non-empty text
            for cat in DeclutterCategory.allCases {
                #expect(!cat.localizedTitle(in: locale).isEmpty)
                #expect(!cat.localizedSubtitle(in: locale).isEmpty)
                #expect(!cat.localizedSafetyReason(in: locale).isEmpty)
            }
            for reason in FileClutterReason.allCases {
                #expect(!reason.localizedBadgeTitle(in: locale).isEmpty)
                #expect(!reason.localizedSafetyReason(in: locale).isEmpty)
            }
            for videoPreset in VideoCompressionPreset.allCases {
                #expect(!videoPreset.localizedTitle(in: locale).isEmpty)
                #expect(!videoPreset.localizedSubtitle(in: locale).isEmpty)
            }
            for photoPreset in ImageSqueezePreset.allCases {
                #expect(!photoPreset.localizedTitle(in: locale).isEmpty)
                #expect(!photoPreset.localizedSubtitle(in: locale).isEmpty)
            }
        }
    }

    @MainActor
    @Test("AppLocalizer auto-detects preferred languages on first launch and persists live language overrides deterministically")
    func localeAutoDetectionAndLiveOverridePersistence() throws {
        #expect(AppLocale.resolve(preferredLanguages: ["en-US"]) == .en)
        #expect(AppLocale.resolve(preferredLanguages: ["es-MX", "en-US"]) == .es)
        #expect(AppLocale.resolve(preferredLanguages: ["de-AT"]) == .de)
        #expect(AppLocale.resolve(preferredLanguages: ["fr-CA"]) == .fr)
        #expect(AppLocale.resolve(preferredLanguages: ["ja-JP"]) == .ja)
        #expect(AppLocale.resolve(preferredLanguages: ["zh-Hans-CN"]) == .zhHans)
        #expect(AppLocale.resolve(preferredLanguages: ["zh-CN"]) == .zhHans)
        #expect(AppLocale.resolve(preferredLanguages: ["zh_SG"]) == .zhHans)
        #expect(AppLocale.resolve(preferredLanguages: ["zh-Hant-TW", "de-DE"]) == .de)
        #expect(AppLocale.resolve(preferredLanguages: ["ko-KR", "it-IT"]) == .en)

        let suiteName = "com.clearmycraft.ClearMyiPhone.l10n.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        // First launch: no override set -> auto-detects Japanese
        let localizer = AppLocalizer(
            userDefaults: defaults,
            preferredLanguagesProvider: { ["ja-JP", "en-US"] }
        )
        #expect(localizer.isUsingSystemDefault)
        #expect(localizer.overrideLocale == nil)
        #expect(localizer.locale == .ja)
        #expect(localizer.t(.tabDeclutter) == "整理")

        // Live switch to Spanish -> updates immediately and persists under clearmyiphone.locale_override
        localizer.setOverride(.es)
        #expect(!localizer.isUsingSystemDefault)
        #expect(localizer.overrideLocale == .es)
        #expect(localizer.locale == .es)
        #expect(localizer.t(.tabDeclutter) == "Limpiar")
        #expect(defaults.string(forKey: "clearmyiphone.locale_override") == "es")

        // Live switch to Simplified Chinese
        localizer.setOverride(.zhHans)
        #expect(localizer.locale == .zhHans)
        #expect(localizer.t(.tabDeclutter) == "清理")
        #expect(defaults.string(forKey: AppLocalizer.overrideDefaultsKey) == "zh-Hans")

        // Re-initializing from same UserDefaults restores saved override regardless of system language
        let reloaded = AppLocalizer(
            userDefaults: defaults,
            preferredLanguagesProvider: { ["fr-FR"] }
        )
        #expect(reloaded.overrideLocale == .zhHans)
        #expect(reloaded.locale == .zhHans)

        // Resetting to System Default removes override and adopts system French immediately
        reloaded.setOverride(nil)
        #expect(reloaded.isUsingSystemDefault)
        #expect(defaults.string(forKey: AppLocalizer.overrideDefaultsKey) == nil)
        #expect(reloaded.locale == .fr)
        #expect(reloaded.t(.tabDeclutter) == "Nettoyer")
    }

    @Test("ImageSqueezer shrinks oversized PNG, BMP, and 100%-quality JPEG buffers via ImageIO while preserving exact pixel dimensions")
    func imageIOSqueezingShrinksPNGBMPAndJPEGPreservingDimensions() throws {
        let width = 840
        let height = 620
        let cgImage = try Self.makeDetailedTestCGImage(width: width, height: height)

        let pngData = try Self.encodeTestImage(cgImage, utType: UTType.png.identifier, quality: nil)
        let bmpData = try Self.encodeTestImage(cgImage, utType: UTType.bmp.identifier, quality: nil)
        let jpeg100Data = try Self.encodeTestImage(cgImage, utType: UTType.jpeg.identifier, quality: 1.0)

        // 1. Squeeze PNG -> visually lossless HEIC/JPEG
        let squeezedPNG = try ImageSqueezer.squeezeImageData(data: pngData, preset: .visuallyLosslessHEIC)
        #expect(squeezedPNG.afterBytes < squeezedPNG.beforeBytes)
        #expect(squeezedPNG.savedBytes > 0)
        #expect(squeezedPNG.savingsPercent >= 35)
        #expect(squeezedPNG.pixelWidth == width)
        #expect(squeezedPNG.pixelHeight == height)
        #expect(try Self.verifyDecodedDimensions(squeezedPNG.data) == (width, height))

        // 2. Squeeze BMP -> universal JPEG & compact HEIC
        let squeezedBMP = try ImageSqueezer.squeezeImageData(data: bmpData, preset: .universalJPEG)
        #expect(squeezedBMP.afterBytes < squeezedBMP.beforeBytes)
        #expect(squeezedBMP.savingsPercent >= 65)
        #expect(squeezedBMP.pixelWidth == width)
        #expect(squeezedBMP.pixelHeight == height)
        #expect(try Self.verifyDecodedDimensions(squeezedBMP.data) == (width, height))

        // 3. Squeeze high-bitrate q1.0 JPEG -> balanced compact HEIC/JPEG
        let squeezedJPEG = try ImageSqueezer.squeezeImageData(data: jpeg100Data, preset: .balancedCompactHEIC)
        #expect(squeezedJPEG.afterBytes < squeezedJPEG.beforeBytes)
        #expect(squeezedJPEG.savingsPercent >= 25)
        #expect(squeezedJPEG.pixelWidth == width)
        #expect(squeezedJPEG.pixelHeight == height)
        #expect(try Self.verifyDecodedDimensions(squeezedJPEG.data) == (width, height))
    }

    @Test("FilesScanner detects > 4 MB oversized image files and ImageSqueezer quarantines originals for 1-tap restore")
    func oversizedImageFileDetectionSqueezeAndQuarantineRestore() throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneImageSqueezeTest-\(UUID().uuidString)", isDirectory: true)
        let downloadsDir = tempRoot.appendingPathComponent("Downloads", isDirectory: true)
        try FileManager.default.createDirectory(at: downloadsDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        // 1440 x 960 x 3-4 Bpp uncompressed BMP exceeds 4 MB (> 4_000_000 bytes)
        let width = 1440
        let height = 960
        let cgImage = try Self.makeDetailedTestCGImage(width: width, height: height)
        let bmpData = try Self.encodeTestImage(cgImage, utType: UTType.bmp.identifier, quality: nil)
        #expect(Int64(bmpData.count) > ImageSqueezer.defaultOversizedPhotoMinBytes)

        let bmpURL = downloadsDir.appendingPathComponent("WhiteboardCapture.bmp")
        try bmpData.write(to: bmpURL)

        let scanned = try FilesScanner.scan(roots: [downloadsDir])
        #expect(scanned.count == 1)
        #expect(scanned[0].reasons.contains(.oversizedImage))
        #expect(scanned[0].isCompressibleImage)

        // Squeeze on disk and quarantine uncompressed original
        let historyStore = CleanupHistoryStore(
            storageURL: tempRoot.appendingPathComponent("history.json"),
            quarantineDirectoryURL: tempRoot.appendingPathComponent("Quarantine", isDirectory: true)
        )
        let (result, outputURL, historyEntry) = try ImageSqueezer.squeezeImageFile(
            at: bmpURL,
            preset: .visuallyLosslessHEIC,
            historyStore: historyStore
        )

        #expect(FileManager.default.fileExists(atPath: outputURL.path))
        #expect(!FileManager.default.fileExists(atPath: bmpURL.path))
        #expect(result.afterBytes < result.beforeBytes)
        #expect(result.pixelWidth == width && result.pixelHeight == height)

        let entry = try #require(historyEntry)
        #expect(entry.kind == .photoSqueeze)
        #expect(entry.recoveryStatus.canRestoreInApp)

        // 1-tap restore puts original uncompressed > 4 MB BMP back and cleans up replacement
        let restored = historyStore.restoreQuarantinedEntry(id: entry.id)
        #expect(restored == 1)
        #expect(FileManager.default.fileExists(atPath: bmpURL.path))
        #expect(try Data(contentsOf: bmpURL).count == bmpData.count)
        if outputURL.standardizedFileURL.path != bmpURL.standardizedFileURL.path {
            #expect(!FileManager.default.fileExists(atPath: outputURL.path))
        }

        // PhotoKit candidate detection check (> 4 MB screenshots & photos detected, videos/Live Photos excluded)
        let oversizedCandidates = ImageSqueezer.detectOversizedPhotos(in: DemoLibrary.mediaCandidates())
        #expect(!oversizedCandidates.isEmpty)
        #expect(oversizedCandidates.allSatisfy { !$0.isVideo && !$0.isLivePhoto && $0.byteSize > 4_000_000 })
    }

    // MARK: - Test Image Helpers

    private static func makeDetailedTestCGImage(width: Int, height: Int) throws -> CGImage {
        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let offset = (y * width + x) * 4
                let r = UInt8((x * 255 / max(1, width - 1)) ^ ((y & 0x1F) << 2))
                let g = UInt8((y * 255 / max(1, height - 1)) ^ ((x & 0x1F) << 2))
                let b = UInt8(((x &+ y &* 3) & 0xFF) ^ ((x &* y) & 0x3F))
                pixels[offset] = r
                pixels[offset + 1] = g
                pixels[offset + 2] = b
                pixels[offset + 3] = 255
            }
        }

        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        return try pixels.withUnsafeMutableBytes { rawBuffer -> CGImage in
            let base = try #require(rawBuffer.baseAddress)
            let ctx = try #require(CGContext(
                data: base,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ))
            return try #require(ctx.makeImage())
        }
    }

    private static func encodeTestImage(_ cgImage: CGImage, utType: String, quality: Double?) throws -> Data {
        let out = NSMutableData()
        let dest = try #require(CGImageDestinationCreateWithData(
            out as CFMutableData,
            utType as CFString,
            1,
            nil
        ))
        var props: [CFString: Any] = [:]
        if let quality {
            props[kCGImageDestinationLossyCompressionQuality] = quality
        }
        CGImageDestinationAddImage(dest, cgImage, props as CFDictionary)
        #expect(CGImageDestinationFinalize(dest))
        return out as Data
    }

    private static func verifyDecodedDimensions(_ data: Data) throws -> (Int, Int) {
        let src = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let img = try #require(CGImageSourceCreateImageAtIndex(src, 0, nil))
        return (img.width, img.height)
    }
}
