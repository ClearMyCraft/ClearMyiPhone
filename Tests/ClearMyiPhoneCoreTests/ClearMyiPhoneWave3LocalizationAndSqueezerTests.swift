import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import ClearMyiPhoneCore

@Suite("ClearMyiPhone v0.2.1 Whole-App 6-Language Localization & ImageIO Photo Squeezer")
struct ClearMyiPhoneWave3LocalizationAndSqueezerTests {

    @Test("All 6 locales (en, es, de, fr, ja, zh-Hans) have 100% non-empty translations and identical placeholder sets for every key")
    func sixLocaleTranslationCompletenessAndPlaceholderParity() {
        #expect(AppLocale.allCases.map(\.rawValue) == ["en", "es", "de", "fr", "ja", "zh-Hans"])
        #expect(AppLocale.allCases.map(\.nativeDisplayName) == [
            "English", "Español", "Deutsch", "Français", "日本語", "简体中文"
        ])

        let allKeys = L10nKey.allCases
        #expect(allKeys.count >= 300)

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

                // Verify {0}, {1}, ... placeholder parity against English template
                let enPlaceholders = Self.extractPlaceholders(in: AppLocalizer.string(key, locale: .en))
                let locPlaceholders = Self.extractPlaceholders(in: rendered)
                #expect(
                    enPlaceholders == locPlaceholders,
                    "Placeholder mismatch for \(key.rawValue) in \(locale.rawValue): expected \(enPlaceholders), got \(locPlaceholders)"
                )
            }
        }
    }

    @Test("SystemDataExplainer, categories, schedules, cleanup history, trends, calendar/contacts shield, and demo items localize across all 6 locales")
    func localizedCoreModelsAndSystemDataExplainerAcrossAllSixLocales() {
        let demoSnap = DemoLibrary.storageSnapshot()
        let demoMedia = DemoLibrary.mediaCandidates()
        let demoReport = PhotoDeclutterEngine.analyze(candidates: demoMedia)
        let calReport = CalendarSpamScanner.analyze(
            calendars: DemoLibrary.calendarRecords(),
            events: DemoLibrary.calendarEvents()
        )
        let contactsReport = ContactsDeclutterEngine.analyze(contacts: DemoLibrary.contactRecords())
        let metaSummary = DemoLibrary.sampleMetadataSummary()

        let enComponents = SystemDataExplainer.components(in: .en)
        let enRunawayDiag = SystemDataExplainer.diagnose(
            snapshot: demoSnap,
            explicitSystemDataOverheadBytes: DemoLibrary.demoSystemDataOverheadBytes,
            locale: .en
        )

        for locale in AppLocale.allCases {
            // 1. DeclutterCategory & FileClutterReason
            for cat in DeclutterCategory.allCases {
                #expect(!cat.localizedTitle(in: locale).isEmpty)
                #expect(!cat.localizedSubtitle(in: locale).isEmpty)
                #expect(!cat.localizedSafetyReason(in: locale).isEmpty)
                if locale != .en {
                    #expect(cat.localizedTitle(in: locale) != cat.localizedTitle(in: .en))
                    #expect(cat.localizedSafetyReason(in: locale) != cat.localizedSafetyReason(in: .en))
                }
            }
            for reason in FileClutterReason.allCases {
                #expect(!reason.localizedBadgeTitle(in: locale).isEmpty)
                #expect(!reason.localizedSafetyReason(in: locale).isEmpty)
                if locale != .en {
                    #expect(reason.localizedBadgeTitle(in: locale) != reason.localizedBadgeTitle(in: .en))
                    #expect(reason.localizedSafetyReason(in: locale) != reason.localizedSafetyReason(in: .en))
                }
            }

            // 2. Presets & ThermalLevel
            for videoPreset in VideoCompressionPreset.allCases {
                #expect(!videoPreset.localizedTitle(in: locale).isEmpty)
                #expect(!videoPreset.localizedSubtitle(in: locale).isEmpty)
            }
            for photoPreset in ImageSqueezePreset.allCases {
                #expect(!photoPreset.localizedTitle(in: locale).isEmpty)
                #expect(!photoPreset.localizedSubtitle(in: locale).isEmpty)
            }
            for thermal in ThermalLevel.allCases {
                #expect(!thermal.localizedTitle(in: locale).isEmpty)
                #expect(!thermal.localizedStatusDescription(in: locale).isEmpty)
                if locale != .en {
                    #expect(thermal.localizedStatusDescription(in: locale) != thermal.localizedStatusDescription(in: .en))
                }
            }

            // 3. SystemDataExplainer 6 buckets + runaway/staging/healthy diagnoses
            let comps = SystemDataExplainer.components(in: locale)
            #expect(comps.count == 6)
            for (idx, comp) in comps.enumerated() {
                #expect(!comp.title.isEmpty)
                #expect(!comp.plainExplanation.isEmpty)
                #expect(!comp.actionHint.isEmpty)
                #expect(!comp.scope.localizedTitle(in: locale).isEmpty)
                if locale != .en {
                    #expect(comp.title != enComponents[idx].title)
                    #expect(comp.plainExplanation != enComponents[idx].plainExplanation)
                }
            }

            let diag = SystemDataExplainer.diagnose(
                snapshot: demoSnap,
                explicitSystemDataOverheadBytes: DemoLibrary.demoSystemDataOverheadBytes,
                locale: locale
            )
            #expect(diag.severity == .runawaySystemDataCacheBug)
            #expect(diag.remediationSteps.count == 3)
            #expect(!diag.headline.isEmpty)
            #expect(!diag.plainSummary.isEmpty)
            if locale != .en {
                #expect(diag.headline != enRunawayDiag.headline)
                #expect(diag.plainSummary != enRunawayDiag.plainSummary)
                #expect(diag.remediationSteps != enRunawayDiag.remediationSteps)
            }

            // 4. Schedules, Low-Storage Alerts, Cleanup History, Trends & Swipe Filters
            for cadence in ScanReminderCadence.allCases {
                #expect(!cadence.localizedTitle(in: locale).isEmpty)
                #expect(!cadence.localizedScheduleDescription(in: locale).isEmpty)
            }
            for threshold in LowStorageAlertThreshold.allCases {
                #expect(!threshold.localizedTitle(in: locale).isEmpty)
            }
            let eval = ScanScheduleEvaluator.evaluateLowStorage(
                freeBytes: 4_200_000_000,
                threshold: .gb10,
                estimatedReclaimableBytes: 12_500_000_000,
                locale: locale
            )
            #expect(eval.shouldAlert)
            #expect(!eval.alertTitle.isEmpty && !eval.alertBody.isEmpty)

            for kind in CleanupActionKind.allCases {
                #expect(!kind.localizedTitle(in: locale).isEmpty)
            }
            let recBadge = CleanupRecoveryStatus.optimizedCopySaved.localizedBadgeLabel(in: locale)
            #expect(!recBadge.isEmpty)

            let trendDelta = CategoryGrowthDelta(categoryName: "4K Videos", previousBytes: 1_000_000_000, currentBytes: 2_500_000_000)
            #expect(!trendDelta.localizedCategoryName(in: locale).isEmpty)
            #expect(!trendDelta.localizedFormattedSignedDelta(in: locale).isEmpty)

            let buckets = SwipeDeclutterEngine.monthBuckets(from: demoMedia, locale: locale)
            #expect(!buckets.isEmpty)
            #expect(!SwipeDeckFilter.recent.localizedTitle(in: locale).isEmpty)

            // 5. Calendar Spam, Contacts Merger, EXIF Tags, Clusters & Demo Media
            for finding in calReport.flaggedEvents {
                #expect(!finding.localizedMatchedIndicator(in: locale).isEmpty)
                #expect(!finding.event.localizedTitle(in: locale).isEmpty)
            }
            for cluster in contactsReport.duplicateClusters {
                #expect(!cluster.localizedMatchReason(in: locale).isEmpty)
            }
            let privacyTags = metaSummary.localizedDetectedPrivacyTags(in: locale)
            #expect(privacyTags.count == 3)
            if locale != .en {
                #expect(privacyTags[0] != metaSummary.localizedDetectedPrivacyTags(in: .en)[0])
            }
            for cluster in demoReport.clusters {
                #expect(!cluster.localizedTitle(in: locale).isEmpty)
                #expect(!cluster.localizedCapturedWindowDescription(in: locale).isEmpty)
                if locale != .en {
                    #expect(cluster.localizedCapturedWindowDescription(in: locale) != cluster.localizedCapturedWindowDescription(in: .en))
                }
            }
        }
    }

    @Test("Zero unlocalized hardcoded Text/Button/Label/navigationTitle/alert string literals remain in App/ and Info.plist matches the latest release")
    func zeroHardcodedUIProseInAppAndBundleMetadataParity() throws {
        let repoRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()

        let appDir = repoRoot.appendingPathComponent("App", isDirectory: true)
        let swiftFiles = try FileManager.default.contentsOfDirectory(at: appDir, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }

        #expect(swiftFiles.count >= 18)

        let forbiddenCallPattern = try NSRegularExpression(
            pattern: #"\b(Text|Button|Label|navigationTitle|alert|confirmationDialog|Toggle|Picker|Section|TextField|accessibilityLabel|accessibilityHint)\s*\(\s*""#
        )

        for fileURL in swiftFiles {
            let source = try String(contentsOf: fileURL, encoding: .utf8)
            let range = NSRange(source.startIndex..<source.endIndex, in: source)
            let matches = forbiddenCallPattern.matches(in: source, options: [], range: range)
            #expect(
                matches.isEmpty,
                "Found hardcoded UI string literal in \(fileURL.lastPathComponent)"
            )
        }

        // Verify Info.plist matches the newest release in CHANGELOG.md, and all 6 .lproj bundle directories
        let infoPlistURL = repoRoot.appendingPathComponent("Resources/Info.plist")
        let plistData = try Data(contentsOf: infoPlistURL)
        let plist = try #require(
            try PropertyListSerialization.propertyList(from: plistData, format: nil) as? [String: Any]
        )
        let changelog = try String(contentsOf: repoRoot.appendingPathComponent("CHANGELOG.md"), encoding: .utf8)
        let latestRelease = try #require(changelog.firstMatch(of: /(?m)^## \[(\d+\.\d+\.\d+)\]/))
        #expect(plist["CFBundleShortVersionString"] as? String == String(latestRelease.1))
        #expect(Int(plist["CFBundleVersion"] as? String ?? "") != nil)
        #expect(plist["CFBundleLocalizations"] as? [String] == ["en", "es", "de", "fr", "ja", "zh-Hans"])

        for locale in AppLocale.allCases {
            let lprojDir = repoRoot.appendingPathComponent("Resources/\(locale.rawValue).lproj", isDirectory: true)
            let localizableStrings = lprojDir.appendingPathComponent("Localizable.strings")
            let infoPlistStrings = lprojDir.appendingPathComponent("InfoPlist.strings")
            #expect(FileManager.default.fileExists(atPath: localizableStrings.path))
            #expect(FileManager.default.fileExists(atPath: infoPlistStrings.path))
            #expect(!(try String(contentsOf: localizableStrings, encoding: .utf8)).isEmpty)
            #expect(!(try String(contentsOf: infoPlistStrings, encoding: .utf8)).isEmpty)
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
        #expect(localizer.selectedOverride == nil)
        #expect(localizer.locale == .ja)
        #expect(localizer.resolvedLocale == .ja)
        #expect(localizer.t(.tabDeclutter) == "整理")

        // Live switch to Spanish -> updates immediately and persists under clearmyiphone.locale_override
        localizer.selectedOverride = .es
        #expect(!localizer.isUsingSystemDefault)
        #expect(localizer.overrideLocale == .es)
        #expect(localizer.selectedOverride == .es)
        #expect(localizer.resolvedLocale == .es)
        #expect(localizer.t(.tabDeclutter) == "Limpiar")
        #expect(localizer.f(.cleanupBatchesBadge, 4) == "4 lotes")
        #expect(defaults.string(forKey: "clearmyiphone.locale_override") == "es")

        // Live switch to Simplified Chinese
        localizer.setOverride(.zhHans)
        #expect(localizer.resolvedLocale == .zhHans)
        #expect(localizer.t(.tabDeclutter) == "清理")
        #expect(defaults.string(forKey: AppLocalizer.overrideDefaultsKey) == "zh-Hans")

        // Re-initializing from same UserDefaults restores saved override regardless of system language
        let reloaded = AppLocalizer(
            userDefaults: defaults,
            preferredLanguagesProvider: { ["fr-FR"] }
        )
        #expect(reloaded.overrideLocale == .zhHans)
        #expect(reloaded.resolvedLocale == .zhHans)

        // Resetting to System Default removes override and adopts system French immediately
        reloaded.setOverride(nil)
        #expect(reloaded.isUsingSystemDefault)
        #expect(defaults.string(forKey: AppLocalizer.overrideDefaultsKey) == nil)
        #expect(reloaded.resolvedLocale == .fr)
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

        let restored = historyStore.restoreQuarantinedEntry(id: entry.id)
        #expect(restored == 1)
        #expect(FileManager.default.fileExists(atPath: bmpURL.path))
        #expect(try Data(contentsOf: bmpURL).count == bmpData.count)
        if outputURL.standardizedFileURL.path != bmpURL.standardizedFileURL.path {
            #expect(!FileManager.default.fileExists(atPath: outputURL.path))
        }

        let oversizedCandidates = ImageSqueezer.detectOversizedPhotos(in: DemoLibrary.mediaCandidates())
        #expect(!oversizedCandidates.isEmpty)
        #expect(oversizedCandidates.allSatisfy { !$0.isVideo && !$0.isLivePhoto && $0.byteSize > 4_000_000 })
    }

    // MARK: - Helpers

    private static func extractPlaceholders(in text: String) -> Set<String> {
        guard let regex = try? NSRegularExpression(pattern: #"\{\d+\}"#) else { return [] }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        let matches = regex.matches(in: text, options: [], range: range)
        return Set(matches.compactMap { match in
            Range(match.range, in: text).map { String(text[$0]) }
        })
    }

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
