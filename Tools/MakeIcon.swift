import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

@main
struct MakeIcon {
    static func main() throws {
        let args = CommandLine.arguments
        let sourcePath = args.count > 1 ? args[1] : "Resources/LogoSource.png"
        let outPath = args.count > 2 ? args[2] : "Resources/AppIcon1024.png"

        let sourceURL = URL(fileURLWithPath: sourcePath)
        guard let imgSource = CGImageSourceCreateWithURL(sourceURL as CFURL, nil),
              let fgImage = CGImageSourceCreateImageAtIndex(imgSource, 0, nil)
        else {
            fputs("Failed to read source image at \(sourcePath)\n", stderr)
            exit(1)
        }

        let size = 1024
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        // Use noneSkipLast so the output PNG has NO alpha channel (strict Apple iOS App Store icon rule).
        guard let ctx = CGContext(
            data: nil,
            width: size,
            height: size,
            bitsPerComponent: 8,
            bytesPerRow: size * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else {
            fputs("Failed to create CGContext\n", stderr)
            exit(1)
        }

        let fullRect = CGRect(x: 0, y: 0, width: size, height: size)

        // 1. Deep obsidian #0b0c18 base canvas
        ctx.setFillColor(CGColor(srgbRed: 11.0 / 255.0, green: 12.0 / 255.0, blue: 24.0 / 255.0, alpha: 1.0))
        ctx.fill(fullRect)

        // 2. Subtle top-lit ambient aurora glow behind the 3D glass iPhone
        let glowColors = [
            CGColor(srgbRed: 158.0 / 255.0, green: 84.0 / 255.0, blue: 255.0 / 255.0, alpha: 0.42),
            CGColor(srgbRed: 236.0 / 255.0, green: 72.0 / 255.0, blue: 153.0 / 255.0, alpha: 0.20),
            CGColor(srgbRed: 11.0 / 255.0, green: 12.0 / 255.0, blue: 24.0 / 255.0, alpha: 0.0)
        ] as CFArray
        let locations: [CGFloat] = [0.0, 0.48, 1.0]
        if let gradient = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: locations) {
            ctx.drawRadialGradient(
                gradient,
                startCenter: CGPoint(x: 512, y: 650),
                startRadius: 20,
                endCenter: CGPoint(x: 512, y: 540),
                endRadius: 520,
                options: [.drawsAfterEndLocation]
            )
        }

        // Secondary indigo-cyan bottom-right accent glow
        let accentColors = [
            CGColor(srgbRed: 79.0 / 255.0, green: 70.0 / 255.0, blue: 229.0 / 255.0, alpha: 0.30),
            CGColor(srgbRed: 11.0 / 255.0, green: 12.0 / 255.0, blue: 24.0 / 255.0, alpha: 0.0)
        ] as CFArray
        if let accentGrad = CGGradient(colorsSpace: colorSpace, colors: accentColors, locations: [0.0, 1.0]) {
            ctx.drawRadialGradient(
                accentGrad,
                startCenter: CGPoint(x: 720, y: 260),
                startRadius: 10,
                endCenter: CGPoint(x: 700, y: 260),
                endRadius: 420,
                options: []
            )
        }

        // 3. Composite the 3D transparent logo centered at subtle optical scale
        ctx.interpolationQuality = .high
        let drawSize: CGFloat = 956
        let origin = (CGFloat(size) - drawSize) / 2.0
        ctx.draw(fgImage, in: CGRect(x: origin, y: origin, width: drawSize, height: drawSize))

        guard let outImage = ctx.makeImage() else {
            fputs("Failed to render output CGImage\n", stderr)
            exit(1)
        }

        let outURL = URL(fileURLWithPath: outPath)
        guard let dest = CGImageDestinationCreateWithURL(
            outURL as CFURL,
            UTType.png.identifier as CFString,
            1,
            nil
        ) else {
            fputs("Failed to create PNG destination at \(outPath)\n", stderr)
            exit(1)
        }

        let props: [CFString: Any] = [
            kCGImagePropertyHasAlpha: false
        ]
        CGImageDestinationAddImage(dest, outImage, props as CFDictionary)
        guard CGImageDestinationFinalize(dest) else {
            fputs("Failed to finalize PNG at \(outPath)\n", stderr)
            exit(1)
        }
    }
}
