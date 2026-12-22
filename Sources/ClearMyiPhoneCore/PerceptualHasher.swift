import Foundation

/// Fast, 100% on-device 64-bit Difference Hash (`dHash`) and Laplacian edge-variance blur analyzer.
public enum PerceptualHasher {
    /// Computes a 64-bit horizontal gradient difference hash from a 9×8 row-major grayscale buffer.
    public static func dHash(grayscale9x8: [UInt8]) -> UInt64 {
        precondition(grayscale9x8.count == 72, "dHash expects exactly 9x8 = 72 grayscale samples")
        var hash: UInt64 = 0
        var bitIndex: UInt64 = 0
        for row in 0..<8 {
            let rowOffset = row * 9
            for col in 0..<8 {
                let left = grayscale9x8[rowOffset + col]
                let right = grayscale9x8[rowOffset + col + 1]
                if left > right {
                    hash |= (1 << bitIndex)
                }
                bitIndex += 1
            }
        }
        return hash
    }

    /// Downsamples an arbitrary RGBA8 buffer into a 9×8 BT.709 luminance grid and returns its 64-bit dHash.
    public static func dHash(rgbaPixels: [UInt8], width: Int, height: Int) -> UInt64 {
        guard width > 0, height > 0, rgbaPixels.count >= width * height * 4 else {
            return 0
        }
        var grid = [UInt8](repeating: 0, count: 72)
        for gy in 0..<8 {
            let y0 = (gy * height) / 8
            let y1 = max(y0 + 1, ((gy + 1) * height) / 8)
            for gx in 0..<9 {
                let x0 = (gx * width) / 9
                let x1 = max(x0 + 1, ((gx + 1) * width) / 9)
                var sum = 0.0
                var count = 0
                for y in y0..<min(height, y1) {
                    let rowBase = y * width * 4
                    for x in x0..<min(width, x1) {
                        let idx = rowBase + x * 4
                        let r = Double(rgbaPixels[idx])
                        let g = Double(rgbaPixels[idx + 1])
                        let b = Double(rgbaPixels[idx + 2])
                        sum += 0.2126 * r + 0.7152 * g + 0.0722 * b
                        count += 1
                    }
                }
                let avg = count > 0 ? (sum / Double(count)) : 0.0
                grid[gy * 9 + gx] = UInt8(clamping: Int(avg.rounded()))
            }
        }
        return dHash(grayscale9x8: grid)
    }

    /// Hardware POPCNT Hamming distance between two 64-bit perceptual hashes (`0` = identical, `64` = inverted).
    public static func hammingDistance(_ lhs: UInt64, _ rhs: UInt64) -> Int {
        (lhs ^ rhs).nonzeroBitCount
    }

    /// `false` for hashes that carry almost no picture detail (all bits equal, or nearly so). Blank pages, clear
    /// skies and smooth gradients all end up here, so two such photos matching does not make them duplicates.
    public static func isInformative(_ hash: UInt64) -> Bool {
        (6...58).contains(hash.nonzeroBitCount)
    }

    /// Maps Hamming distance (`0...64`) to an intuitive visual similarity percentage (`0...100`).
    public static func similarityPercent(_ lhs: UInt64, _ rhs: UInt64) -> Int {
        let distance = hammingDistance(lhs, rhs)
        let ratio = max(0.0, 1.0 - (Double(distance) / 64.0))
        return Int((ratio * 100.0).rounded())
    }
}

public enum BlurAnalyzer {
    /// Default sharpness threshold below which a photo is considered blurry / out-of-focus.
    public static let defaultSharpnessThreshold: Double = 18.0

    /// Converts an RGBA8 pixel buffer into normalized `0...255` BT.709 luminance samples.
    public static func rgbaToLuminance(_ rgba: [UInt8], width: Int, height: Int) -> [Double] {
        guard width > 0, height > 0, rgba.count >= width * height * 4 else { return [] }
        var lum = [Double](repeating: 0, count: width * height)
        for i in 0..<(width * height) {
            let base = i * 4
            let r = Double(rgba[base])
            let g = Double(rgba[base + 1])
            let b = Double(rgba[base + 2])
            lum[i] = 0.2126 * r + 0.7152 * g + 0.0722 * b
        }
        return lum
    }

    /// Computes normalized 2D Laplacian edge variance sharpness score from a grayscale luminance buffer (`0...255`).
    /// Crisp focused edges produce high Laplacian variance (`30...98+`); motion/defocus blur collapses toward `0...15`.
    public static func sharpnessScore(luminance: [Double], width: Int, height: Int) -> Double {
        guard width >= 3, height >= 3, luminance.count >= width * height else {
            return 0.0
        }

        var sum = 0.0
        var sumSq = 0.0
        var count = 0

        for y in 1..<(height - 1) {
            let row = y * width
            let upRow = (y - 1) * width
            let downRow = (y + 1) * width
            for x in 1..<(width - 1) {
                let center = luminance[row + x]
                let laplacian =
                    luminance[upRow + x] +
                    luminance[downRow + x] +
                    luminance[row + x - 1] +
                    luminance[row + x + 1] -
                    (4.0 * center)
                sum += laplacian
                sumSq += laplacian * laplacian
                count += 1
            }
        }

        guard count > 0 else { return 0.0 }
        let mean = sum / Double(count)
        let variance = max(0.0, (sumSq / Double(count)) - (mean * mean))
        // Smooth logarithmic-linear compression onto a 0...100 human-readable sharpness scale.
        let scaled = sqrt(variance) * 1.15
        return min(100.0, scaled)
    }

    public static func isBlurry(sharpnessScore: Double, threshold: Double = defaultSharpnessThreshold) -> Bool {
        sharpnessScore < threshold
    }
}
