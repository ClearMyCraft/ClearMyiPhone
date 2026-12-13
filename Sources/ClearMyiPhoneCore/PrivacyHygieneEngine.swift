import CoreGraphics
import Foundation
import ImageIO
import PDFKit
import UniformTypeIdentifiers

public struct MetadataInspectionSummary: Sendable, Equatable {
    public let pixelWidth: Int
    public let pixelHeight: Int
    public let hasGPSCoordinates: Bool
    public let exifTagCount: Int
    public let tiffAndDeviceTagCount: Int
    public let detectedPrivacyTags: [String]
    public let gpsCoordinateSample: String?

    public init(
        pixelWidth: Int,
        pixelHeight: Int,
        hasGPSCoordinates: Bool,
        exifTagCount: Int,
        tiffAndDeviceTagCount: Int,
        detectedPrivacyTags: [String],
        gpsCoordinateSample: String? = nil
    ) {
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.hasGPSCoordinates = hasGPSCoordinates
        self.exifTagCount = exifTagCount
        self.tiffAndDeviceTagCount = tiffAndDeviceTagCount
        self.detectedPrivacyTags = detectedPrivacyTags
        self.gpsCoordinateSample = gpsCoordinateSample
    }

    public var totalSensitiveFieldCount: Int {
        (hasGPSCoordinates ? 1 : 0) + exifTagCount + tiffAndDeviceTagCount
    }

    public var isClean: Bool {
        !hasGPSCoordinates && exifTagCount == 0 && tiffAndDeviceTagCount == 0
    }

    public func localizedDetectedPrivacyTags(in locale: AppLocale) -> [String] {
        var tags: [String] = []
        if hasGPSCoordinates {
            if let sample = gpsCoordinateSample, !sample.isEmpty {
                tags.append(AppLocalizer.format(.privacyTagExactGPSWithSample, locale: locale, sample))
            } else {
                tags.append(AppLocalizer.string(.privacyTagExactGPS, locale: locale))
            }
        }
        if exifTagCount > 0 {
            tags.append(AppLocalizer.format(.privacyTagExifSummary, locale: locale, exifTagCount))
        }
        if tiffAndDeviceTagCount > 0 {
            tags.append(AppLocalizer.format(.privacyTagDeviceSummary, locale: locale, tiffAndDeviceTagCount))
        }
        return tags
    }
}

public struct ClipboardSanitizeResult: Sendable, Equatable {
    public let originalText: String
    public let cleanedText: String
    public let removedParameters: [String]

    public init(originalText: String, cleanedText: String, removedParameters: [String]) {
        self.originalText = originalText
        self.cleanedText = cleanedText
        self.removedParameters = removedParameters
    }

    public var didModify: Bool {
        cleanedText != originalText
    }
}

public enum PrivacyScrubError: Error, LocalizedError, Sendable, Equatable {
    case unreadableImageSource
    case destinationCreationFailed
    case destinationFinalizeFailed
    case unreadablePDFDocument

    public func localizedDescription(in locale: AppLocale) -> String {
        switch self {
        case .unreadableImageSource:
            return AppLocalizer.string(.errorScrubImageUnreadable, locale: locale)
        case .destinationCreationFailed:
            return AppLocalizer.string(.errorScrubDestinationFailed, locale: locale)
        case .destinationFinalizeFailed:
            return AppLocalizer.string(.errorScrubFinalizeFailed, locale: locale)
        case .unreadablePDFDocument:
            return AppLocalizer.string(.errorScrubPDFUnreadable, locale: locale)
        }
    }

    public var errorDescription: String? {
        localizedDescription(in: AppLocalizer.currentSavedOrSystemLocale())
    }
}

/// On-device ImageIO EXIF/GPS metadata scrubber, PDF metadata cleaner, and clipboard tracking-URL sanitizer.
public enum PrivacyHygieneEngine {
    private static let exactTrackingQueryParams: Set<String> = [
        "fbclid", "gclid", "dclid", "gbraid", "wbraid", "msclkid", "twclid", "ttclid",
        "igshid", "igsh", "si", "mc_eid", "mc_cid", "_hsenc", "_hsmi", "mkt_tok",
        "oly_anon_id", "oly_enc_id", "vero_id", "yclid", "wickedid", "rb_clickid",
        "s_kwcid", "spm", "ref_src", "ref_url"
    ]

    private static let trackingQueryPrefixes: [String] = [
        "utm_", "hsa_", "mtm_", "pk_"
    ]

    // MARK: - Image EXIF / GPS Inspection & Scrubbing

    public static func inspectImageMetadata(data: Data, locale: AppLocale = .en) -> MetadataInspectionSummary? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        else {
            return nil
        }

        let width = (props[kCGImagePropertyPixelWidth] as? Int) ?? 0
        let height = (props[kCGImagePropertyPixelHeight] as? Int) ?? 0

        var badges: [String] = []
        let gpsDict = props[kCGImagePropertyGPSDictionary] as? [CFString: Any]
        let hasGPS = (gpsDict?.isEmpty == false)
        if hasGPS {
            badges.append(AppLocalizer.string(.privacyTagExactGPS, locale: locale))
        }

        let exifDict = props[kCGImagePropertyExifDictionary] as? [CFString: Any] ?? [:]
        let benignExifKeys: Set<CFString> = [
            kCGImagePropertyExifPixelXDimension,
            kCGImagePropertyExifPixelYDimension,
            kCGImagePropertyExifColorSpace
        ]
        let sensitiveExifCount = exifDict.keys.filter { !benignExifKeys.contains($0) }.count
        if sensitiveExifCount > 0 {
            badges.append(AppLocalizer.format(.privacyTagExifSummary, locale: locale, sensitiveExifCount))
        }

        let tiffDict = props[kCGImagePropertyTIFFDictionary] as? [CFString: Any] ?? [:]
        let sensitiveTiffCount = tiffDict.keys.filter { $0 != kCGImagePropertyTIFFOrientation }.count
        let makerAppleDict = props[kCGImagePropertyMakerAppleDictionary] as? [CFString: Any] ?? [:]
        let iptcDict = props[kCGImagePropertyIPTCDictionary] as? [CFString: Any] ?? [:]

        let deviceCount = sensitiveTiffCount + makerAppleDict.count + iptcDict.count
        if deviceCount > 0 {
            badges.append(AppLocalizer.format(.privacyTagDeviceSummary, locale: locale, deviceCount))
        }

        return MetadataInspectionSummary(
            pixelWidth: width,
            pixelHeight: height,
            hasGPSCoordinates: hasGPS,
            exifTagCount: sensitiveExifCount,
            tiffAndDeviceTagCount: deviceCount,
            detectedPrivacyTags: badges
        )
    }

    /// Re-encodes image pixels into a clean container completely devoid of `{GPS}`, `{Exif}`, `{TIFF}` device fields,
    /// `{IPTCDictionary}`, and `{MakerApple}` dictionaries while preserving visual orientation & dimensions.
    public static func scrubImageMetadata(
        data: Data,
        outputUTType: String? = nil,
        compressionQuality: Double = 0.94
    ) throws -> Data {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            throw PrivacyScrubError.unreadableImageSource
        }

        let sourceProps = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let orientation = (sourceProps?[kCGImagePropertyOrientation] as? Int)
            ?? ((sourceProps?[kCGImagePropertyTIFFDictionary] as? [CFString: Any])?[kCGImagePropertyTIFFOrientation] as? Int)

        let sourceType = CGImageSourceGetType(source) as String?
        let targetType = outputUTType ?? sourceType ?? UTType.jpeg.identifier

        let outData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            outData as CFMutableData,
            targetType as CFString,
            1,
            nil
        ) else {
            throw PrivacyScrubError.destinationCreationFailed
        }

        let nullValue: Any = kCFNull!
        var cleanProperties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: compressionQuality,
            kCGImagePropertyGPSDictionary: nullValue,
            kCGImagePropertyExifDictionary: nullValue,
            kCGImagePropertyExifAuxDictionary: nullValue,
            kCGImagePropertyMakerAppleDictionary: nullValue,
            kCGImagePropertyIPTCDictionary: nullValue,
            kCGImagePropertyTIFFDictionary: nullValue
        ]
        if let orientation, orientation > 1 {
            cleanProperties[kCGImagePropertyOrientation] = orientation
        }

        CGImageDestinationAddImage(destination, cgImage, cleanProperties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw PrivacyScrubError.destinationFinalizeFailed
        }
        return outData as Data
    }

    // MARK: - PDF Metadata Scrubbing

    public static func scrubPDFMetadata(data: Data) throws -> Data {
        guard let pdf = PDFDocument(data: data) else {
            throw PrivacyScrubError.unreadablePDFDocument
        }
        pdf.documentAttributes = [:]
        guard let cleanData = pdf.dataRepresentation() else {
            throw PrivacyScrubError.unreadablePDFDocument
        }
        return cleanData
    }

    // MARK: - Tracking URL & Clipboard Sanitizer

    public static func isTrackingParameter(_ name: String) -> Bool {
        let lower = name.lowercased()
        if exactTrackingQueryParams.contains(lower) {
            return true
        }
        return trackingQueryPrefixes.contains { lower.hasPrefix($0) }
    }

    /// Strips tracking query parameters (`utm_*`, `fbclid`, `gclid`, `igshid`, `si`, `mc_eid`, `_hsenc`, `mkt_tok`, etc.)
    /// from standalone URLs or URLs embedded inside copied messages.
    public static func sanitizeTrackingURLs(in text: String) -> ClipboardSanitizeResult {
        guard !text.isEmpty else {
            return ClipboardSanitizeResult(originalText: text, cleanedText: text, removedParameters: [])
        }

        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return sanitizeSingleURLString(text)
        }

        let nsText = text as NSString
        let matches = detector.matches(in: text, options: [], range: NSRange(location: 0, length: nsText.length))
        guard !matches.isEmpty else {
            return sanitizeSingleURLString(text)
        }

        let mutable = NSMutableString(string: text)
        var removed: [String] = []

        for match in matches.reversed() {
            let rawSlice = nsText.substring(with: match.range)
            let single = sanitizeSingleURLString(rawSlice)
            if single.didModify {
                mutable.replaceCharacters(in: match.range, with: single.cleanedText)
                for param in single.removedParameters where !removed.contains(param) {
                    removed.insert(param, at: 0)
                }
            }
        }

        return ClipboardSanitizeResult(
            originalText: text,
            cleanedText: mutable as String,
            removedParameters: removed
        )
    }

    private static func sanitizeSingleURLString(_ raw: String) -> ClipboardSanitizeResult {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var components = URLComponents(string: trimmed),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let items = components.queryItems,
              !items.isEmpty
        else {
            return ClipboardSanitizeResult(originalText: raw, cleanedText: raw, removedParameters: [])
        }

        var kept: [URLQueryItem] = []
        var stripped: [String] = []

        for item in items {
            if isTrackingParameter(item.name) {
                stripped.append(item.name)
            } else {
                kept.append(item)
            }
        }

        guard !stripped.isEmpty else {
            return ClipboardSanitizeResult(originalText: raw, cleanedText: raw, removedParameters: [])
        }

        components.queryItems = kept.isEmpty ? nil : kept
        let rebuilt = components.url?.absoluteString ?? raw
        return ClipboardSanitizeResult(
            originalText: raw,
            cleanedText: rebuilt,
            removedParameters: stripped
        )
    }
}
