import AppKit
import CoreGraphics
import Foundation

@main
struct MakeHeroBanners {
    static func main() throws {
        try renderBanner(
            isDark: true,
            outputPath: "docs/brand/banners/clearmyiphone-hero-dark.png"
        )
        try renderBanner(
            isDark: false,
            outputPath: "docs/brand/banners/clearmyiphone-hero-light.png"
        )
        print("Generated dark and light hero banners.")
    }

    static func renderBanner(isDark: Bool, outputPath: String) throws {
        let width: CGFloat = 1600
        let height: CGFloat = 680
        let size = NSSize(width: width, height: height)

        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(width),
            pixelsHigh: Int(height),
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .calibratedRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            fputs("Failed to allocate bitmap rep\n", stderr)
            exit(1)
        }

        NSGraphicsContext.saveGraphicsState()
        guard let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else {
            fputs("Failed to create NSGraphicsContext\n", stderr)
            exit(1)
        }
        NSGraphicsContext.current = nsCtx
        let cg = nsCtx.cgContext

        let canvasRect = CGRect(origin: .zero, size: size)
        let outerClip = NSBezierPath(roundedRect: canvasRect, xRadius: 28, yRadius: 28)
        outerClip.addClip()

        // 1. Base background
        if isDark {
            NSColor(calibratedRed: 9.0 / 255.0, green: 10.0 / 255.0, blue: 20.0 / 255.0, alpha: 1.0).setFill()
        } else {
            NSColor(calibratedRed: 247.0 / 255.0, green: 246.0 / 255.0, blue: 253.0 / 255.0, alpha: 1.0).setFill()
        }
        canvasRect.fill()

        // 2. Ambient aurora glows
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let glowA = isDark
            ? [
                CGColor(red: 0.60, green: 0.26, blue: 0.98, alpha: 0.34),
                CGColor(red: 0.93, green: 0.28, blue: 0.62, alpha: 0.14),
                CGColor(red: 0.04, green: 0.04, blue: 0.08, alpha: 0.0)
              ]
            : [
                CGColor(red: 0.62, green: 0.32, blue: 0.98, alpha: 0.18),
                CGColor(red: 0.94, green: 0.36, blue: 0.66, alpha: 0.09),
                CGColor(red: 0.97, green: 0.96, blue: 0.99, alpha: 0.0)
              ]
        if let grad1 = CGGradient(colorsSpace: colorSpace, colors: glowA as CFArray, locations: [0.0, 0.5, 1.0]) {
            cg.drawRadialGradient(
                grad1,
                startCenter: CGPoint(x: 340, y: 560),
                startRadius: 0,
                endCenter: CGPoint(x: 360, y: 520),
                endRadius: 620,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }

        let glowB = isDark
            ? [
                CGColor(red: 0.24, green: 0.38, blue: 0.96, alpha: 0.30),
                CGColor(red: 0.04, green: 0.74, blue: 0.86, alpha: 0.12),
                CGColor(red: 0.04, green: 0.04, blue: 0.08, alpha: 0.0)
              ]
            : [
                CGColor(red: 0.28, green: 0.42, blue: 0.96, alpha: 0.16),
                CGColor(red: 0.06, green: 0.72, blue: 0.84, alpha: 0.08),
                CGColor(red: 0.97, green: 0.96, blue: 0.99, alpha: 0.0)
              ]
        if let grad2 = CGGradient(colorsSpace: colorSpace, colors: glowB as CFArray, locations: [0.0, 0.55, 1.0]) {
            cg.drawRadialGradient(
                grad2,
                startCenter: CGPoint(x: 1260, y: 380),
                startRadius: 0,
                endCenter: CGPoint(x: 1240, y: 360),
                endRadius: 560,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }

        // Border frame
        let borderColor = isDark
            ? NSColor.white.withAlphaComponent(0.12)
            : NSColor(calibratedRed: 0.38, green: 0.30, blue: 0.62, alpha: 0.16)
        borderColor.setStroke()
        let borderPath = NSBezierPath(roundedRect: canvasRect.insetBy(dx: 1, dy: 1), xRadius: 27, yRadius: 27)
        borderPath.lineWidth = 2
        borderPath.stroke()

        // 3. Left Column: Brand Icon + Typography + Feature Pills
        let leftX: CGFloat = 88

        if let logo = NSImage(contentsOfFile: "Resources/LogoSource.png") {
            let iconRect = CGRect(x: leftX - 10, y: height - 228, width: 146, height: 146)
            logo.draw(in: iconRect, from: .zero, operation: .sourceOver, fraction: 1.0)
        }

        let eyebrowString = NSString(string: "SWIFT 6  ·  iOS 17+  ·  100% ON-DEVICE")
        let eyebrowAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .bold),
            .foregroundColor: isDark
                ? NSColor(calibratedRed: 0.84, green: 0.72, blue: 1.0, alpha: 1.0)
                : NSColor(calibratedRed: 0.42, green: 0.18, blue: 0.82, alpha: 1.0),
            .kern: 0.8
        ]
        let eyebrowSize = eyebrowString.size(withAttributes: eyebrowAttrs)

        // Eyebrow pill next to icon
        let pillRect = CGRect(x: leftX + 148, y: height - 172, width: eyebrowSize.width + 36, height: 34)
        let pillPath = NSBezierPath(roundedRect: pillRect, xRadius: 17, yRadius: 17)
        (isDark
            ? NSColor.white.withAlphaComponent(0.08)
            : NSColor(calibratedRed: 0.44, green: 0.24, blue: 0.88, alpha: 0.10)).setFill()
        pillPath.fill()
        (isDark
            ? NSColor.white.withAlphaComponent(0.18)
            : NSColor(calibratedRed: 0.44, green: 0.24, blue: 0.88, alpha: 0.24)).setStroke()
        pillPath.lineWidth = 1
        pillPath.stroke()

        eyebrowString.draw(
            at: CGPoint(x: pillRect.minX + 18, y: pillRect.minY + 9),
            withAttributes: eyebrowAttrs
        )

        // Title: ClearMyiPhone
        let primaryText = isDark
            ? NSColor.white
            : NSColor(calibratedRed: 0.08, green: 0.08, blue: 0.15, alpha: 1.0)
        let secondaryText = isDark
            ? NSColor.white.withAlphaComponent(0.72)
            : NSColor(calibratedRed: 0.24, green: 0.25, blue: 0.36, alpha: 1.0)

        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 64, weight: .bold),
            .foregroundColor: primaryText,
            .kern: -1.4
        ]
        NSString(string: "ClearMyiPhone").draw(
            at: CGPoint(x: leftX, y: height - 322),
            withAttributes: titleAttrs
        )

        // Subtitle paragraph
        let paraStyle = NSMutableParagraphStyle()
        paraStyle.lineSpacing = 6
        let subtitleAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 22, weight: .regular),
            .foregroundColor: secondaryText,
            .paragraphStyle: paraStyle
        ]
        let subtitle = "Open-source iOS photo declutterer, perceptual burst deduplicator & Downloads cleaner. Zero telemetry, zero cloud uploads."
        NSString(string: subtitle).draw(
            in: CGRect(x: leftX, y: height - 442, width: 730, height: 105),
            withAttributes: subtitleAttrs
        )

        // Bottom feature chips
        let chips = [
            "64-Bit Perceptual dHash",
            "Laplacian Blur Score",
            "30-Day Recently Deleted",
            "GPL-3.0"
        ]
        var chipX = leftX
        let chipY: CGFloat = 104
        for chip in chips {
            let chipFont = NSFont.systemFont(ofSize: 14, weight: .semibold)
            let textAttrs: [NSAttributedString.Key: Any] = [
                .font: chipFont,
                .foregroundColor: isDark
                    ? NSColor.white.withAlphaComponent(0.90)
                    : NSColor(calibratedRed: 0.18, green: 0.16, blue: 0.30, alpha: 1.0)
            ]
            let textSize = NSString(string: chip).size(withAttributes: textAttrs)
            let rect = CGRect(x: chipX, y: chipY, width: textSize.width + 28, height: 36)
            let path = NSBezierPath(roundedRect: rect, xRadius: 18, yRadius: 18)
            (isDark
                ? NSColor.white.withAlphaComponent(0.07)
                : NSColor.white.withAlphaComponent(0.88)).setFill()
            path.fill()
            (isDark
                ? NSColor.white.withAlphaComponent(0.16)
                : NSColor(calibratedRed: 0.35, green: 0.30, blue: 0.58, alpha: 0.20)).setStroke()
            path.lineWidth = 1
            path.stroke()

            NSString(string: chip).draw(
                at: CGPoint(x: rect.minX + 14, y: rect.minY + 9),
                withAttributes: textAttrs
            )
            chipX += rect.width + 10
        }

        // 4. Right Column: Two Real Framed iPhone 17 Simulator Screenshots!
        drawFramedPhone(
            cg: cg,
            screenshotPath: "docs/screenshots/similar.png",
            frameRect: CGRect(x: 1218, y: 46, width: 274, height: 572),
            tiltDegrees: -5.0
        )
        drawFramedPhone(
            cg: cg,
            screenshotPath: "docs/screenshots/declutter.png",
            frameRect: CGRect(x: 944, y: 54, width: 288, height: 600),
            tiltDegrees: 2.5
        )

        NSGraphicsContext.restoreGraphicsState()

        guard let pngData = rep.representation(using: .png, properties: [:]) else {
            fputs("Failed to encode PNG banner\n", stderr)
            exit(1)
        }
        let outURL = URL(fileURLWithPath: outputPath)
        try FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try pngData.write(to: outURL)
    }

    static func drawFramedPhone(
        cg: CGContext,
        screenshotPath: String,
        frameRect: CGRect,
        tiltDegrees: CGFloat
    ) {
        guard let shot = NSImage(contentsOfFile: screenshotPath) else { return }

        cg.saveGState()
        let center = CGPoint(x: frameRect.midX, y: frameRect.midY)
        cg.translateBy(x: center.x, y: center.y)
        cg.rotate(by: tiltDegrees * .pi / 180.0)
        cg.translateBy(x: -center.x, y: -center.y)

        // Drop shadow + outer titanium chassis
        cg.saveGState()
        cg.setShadow(offset: CGSize(width: 0, height: -14), blur: 34, color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.45))
        let outerPath = NSBezierPath(roundedRect: frameRect, xRadius: 42, yRadius: 42)
        NSColor(calibratedRed: 0.14, green: 0.14, blue: 0.20, alpha: 1.0).setFill()
        outerPath.fill()
        cg.restoreGState()

        // Specular titanium rim
        NSColor(calibratedRed: 0.68, green: 0.64, blue: 0.86, alpha: 0.55).setStroke()
        outerPath.lineWidth = 2.2
        outerPath.stroke()

        // Inner screen bezel
        let screenRect = frameRect.insetBy(dx: 8, dy: 8)
        let screenClip = NSBezierPath(roundedRect: screenRect, xRadius: 35, yRadius: 35)
        cg.saveGState()
        screenClip.addClip()
        shot.draw(in: screenRect, from: .zero, operation: .sourceOver, fraction: 1.0)

        // Crisp Dynamic Island pill
        let islandW = screenRect.width * 0.30
        let islandH: CGFloat = 17
        let islandRect = CGRect(
            x: screenRect.midX - islandW / 2,
            y: screenRect.maxY - islandH - 9,
            width: islandW,
            height: islandH
        )
        let islandPath = NSBezierPath(roundedRect: islandRect, xRadius: islandH / 2, yRadius: islandH / 2)
        NSColor.black.setFill()
        islandPath.fill()
        cg.restoreGState()

        cg.restoreGState()
    }
}
