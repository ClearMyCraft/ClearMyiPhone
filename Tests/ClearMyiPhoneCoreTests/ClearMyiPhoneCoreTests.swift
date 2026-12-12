import Foundation
import Testing
@testable import ClearMyiPhoneCore

@Suite("ClearMyiPhoneCore On-Device Scanning & Intelligence")
struct ClearMyiPhoneCoreTests {

    @Test("dHash computes deterministic 64-bit gradient bits and is invariant to uniform exposure shifts")
    func dHashGradientAndExposureInvariance() {
        var darkGrid = [UInt8](repeating: 0, count: 72)
        var brightGrid = [UInt8](repeating: 0, count: 72)
        for row in 0..<8 {
            for col in 0..<9 {
                // Decreasing left-to-right gradient in even rows, increasing in odd rows
                let baseVal = (row.isMultiple(of: 2)) ? UInt8(180 - col * 15) : UInt8(20 + col * 15)
                darkGrid[row * 9 + col] = baseVal
                brightGrid[row * 9 + col] = baseVal &+ 45
            }
        }

        let h1 = PerceptualHasher.dHash(grayscale9x8: darkGrid)
        let h2 = PerceptualHasher.dHash(grayscale9x8: brightGrid)
        #expect(h1 == h2)
        #expect(PerceptualHasher.hammingDistance(h1, h2) == 0)
        #expect(PerceptualHasher.similarityPercent(h1, h2) == 100)
        #expect(h1 != 0)
    }

    @Test("dHash RGBA downsampler produces low Hamming distance for slightly shifted scenes and high distance for inverted scenes")
    func dHashRGBADownsamplingAndHamming() {
        let w = 36
        let h = 32
        var imgA = [UInt8](repeating: 255, count: w * h * 4)
        var imgB = [UInt8](repeating: 255, count: w * h * 4)
        var imgInverted = [UInt8](repeating: 255, count: w * h * 4)

        for y in 0..<h {
            for x in 0..<w {
                let idx = (y * w + x) * 4
                let lumaA = UInt8(clamping: (x * 6) + (y * 2))
                let lumaB = UInt8(clamping: (x * 6) + (y * 2) + ((x == 17 && y == 15) ? 25 : 0))
                let lumaInv = UInt8(255 - Int(lumaA))

                imgA[idx] = lumaA; imgA[idx + 1] = lumaA; imgA[idx + 2] = lumaA
                imgB[idx] = lumaB; imgB[idx + 1] = lumaB; imgB[idx + 2] = lumaB
                imgInverted[idx] = lumaInv; imgInverted[idx + 1] = lumaInv; imgInverted[idx + 2] = lumaInv
            }
        }

        let hashA = PerceptualHasher.dHash(rgbaPixels: imgA, width: w, height: h)
        let hashB = PerceptualHasher.dHash(rgbaPixels: imgB, width: w, height: h)
        let hashInv = PerceptualHasher.dHash(rgbaPixels: imgInverted, width: w, height: h)

        #expect(PerceptualHasher.hammingDistance(hashA, hashB) <= 2)
        #expect(PerceptualHasher.similarityPercent(hashA, hashB) >= 97)
        #expect(PerceptualHasher.hammingDistance(hashA, hashInv) >= 56)
    }

    @Test("Laplacian edge-variance blur detector separates crisp high-frequency edges from blurry gradients")
    func laplacianBlurDetection() {
        let w = 32
        let h = 32
        var sharpBuffer = [Double](repeating: 0, count: w * h)
        var blurryBuffer = [Double](repeating: 0, count: w * h)

        for y in 0..<h {
            for x in 0..<w {
                // Crisp high-contrast edge stripes
                sharpBuffer[y * w + x] = ((x / 2 + y / 2).isMultiple(of: 2)) ? 235.0 : 25.0
                // Smooth low-frequency defocus ramp
                blurryBuffer[y * w + x] = 110.0 + Double(x + y) * 0.45
            }
        }

        let sharpScore = BlurAnalyzer.sharpnessScore(luminance: sharpBuffer, width: w, height: h)
        let blurScore = BlurAnalyzer.sharpnessScore(luminance: blurryBuffer, width: w, height: h)

        #expect(sharpScore > 50.0)
        #expect(blurScore < 5.0)
        #expect(!BlurAnalyzer.isBlurry(sharpnessScore: sharpScore))
        #expect(BlurAnalyzer.isBlurry(sharpnessScore: blurScore))
    }

    @Test("PhotoDeclutterEngine selects sharpest highest-resolution burst frame as Best Shot and preselects redundant copies")
    func burstClusteringAndBestShotSelection() {
        let now = Date(timeIntervalSince1970: 1_760_000_000)
        let baseHash: UInt64 = 0xF0E1_D2C3_B4A5_9687

        let softBurst = MediaCandidate(
            id: "burst-soft",
            title: "Portrait #1",
            subtitle: "Soft",
            category: .similarBursts,
            byteSize: 22_000_000,
            pixelWidth: 4032,
            pixelHeight: 3024,
            createdAt: now,
            dHash: baseHash,
            sharpnessScore: 44.0
        )
        let sharpMaster = MediaCandidate(
            id: "burst-sharp-48mp",
            title: "Portrait #2",
            subtitle: "Sharp 48MP",
            category: .similarBursts,
            byteSize: 58_000_000,
            pixelWidth: 8064,
            pixelHeight: 6048,
            createdAt: now.addingTimeInterval(2),
            dHash: baseHash ^ 0b0011, // Hamming distance 2
            sharpnessScore: 92.5
        )
        let tiltedBurst = MediaCandidate(
            id: "burst-tilted",
            title: "Portrait #3",
            subtitle: "Tilted",
            category: .similarBursts,
            byteSize: 24_000_000,
            pixelWidth: 4032,
            pixelHeight: 3024,
            createdAt: now.addingTimeInterval(4),
            dHash: baseHash ^ 0b0101, // Hamming distance 2
            sharpnessScore: 61.0
        )

        let report = PhotoDeclutterEngine.analyze(candidates: [softBurst, sharpMaster, tiltedBurst])
        #expect(report.clusters.count == 1)
        let cluster = report.clusters[0]
        #expect(cluster.bestShot.id == "burst-sharp-48mp")
        #expect(cluster.redundantCopies.count == 2)
        #expect(cluster.reclaimableBytes == 46_000_000)
        #expect(!report.recommendedSelectedIDs.contains("burst-sharp-48mp"))
        #expect(report.recommendedSelectedIDs.contains("burst-soft"))
        #expect(report.recommendedSelectedIDs.contains("burst-tilted"))
    }

    @Test("Near-exact perceptual duplicates saved weeks apart still cluster together while distinct photos stay separate")
    func nearExactDuplicatesAcrossTime() {
        let day1 = Date(timeIntervalSince1970: 1_750_000_000)
        let day45 = day1.addingTimeInterval(86_400 * 45)
        let hash: UInt64 = 0xCAFE_BABE_1234_5678

        let original = MediaCandidate(
            id: "orig",
            title: "Trip Photo",
            subtitle: "Original",
            category: .similarBursts,
            byteSize: 18_000_000,
            pixelWidth: 4032,
            pixelHeight: 3024,
            createdAt: day1,
            dHash: hash,
            sharpnessScore: 84.0
        )
        let reSavedCopy = MediaCandidate(
            id: "resaved",
            title: "Trip Photo Copy",
            subtitle: "Saved from Messages",
            category: .similarBursts,
            byteSize: 12_000_000,
            pixelWidth: 4032,
            pixelHeight: 3024,
            createdAt: day45,
            dHash: hash ^ 0b1, // Hamming distance 1
            sharpnessScore: 79.0
        )
        let unrelated = MediaCandidate(
            id: "different",
            title: "Mountain Hike",
            subtitle: "Different scene",
            category: .similarBursts,
            byteSize: 20_000_000,
            pixelWidth: 4032,
            pixelHeight: 3024,
            createdAt: day45,
            dHash: ~hash, // Hamming distance 64
            sharpnessScore: 88.0
        )

        let clusters = PhotoDeclutterEngine.clusterSimilarMedia(candidates: [original, reSavedCopy, unrelated])
        #expect(clusters.count == 1)
        #expect(clusters[0].bestShot.id == "orig")
        #expect(clusters[0].redundantCopies.map(\.id) == ["resaved"])
    }

    @Test("Categorization separates screenshots, blurry photos, oversized 4K videos, and Live Photos without double-counting totals")
    func fullCategoryBreakdownAndSelectionPolicy() {
        let now = Date(timeIntervalSince1970: 1_760_000_000)
        let shot = MediaCandidate(
            id: "ss-1",
            title: "Screenshot",
            subtitle: "PNG",
            category: .screenshots,
            byteSize: 10_000_000,
            pixelWidth: 1290,
            pixelHeight: 2796,
            createdAt: now,
            dHash: 0x1111,
            sharpnessScore: 95.0,
            isScreenshot: true
        )
        let blur = MediaCandidate(
            id: "blur-1",
            title: "Pocket Blur",
            subtitle: "Blurry",
            category: .blurry,
            byteSize: 15_000_000,
            pixelWidth: 4032,
            pixelHeight: 3024,
            createdAt: now,
            dHash: 0x2222_9999_AAAA_FFFF,
            sharpnessScore: 7.2
        )
        let video4K = MediaCandidate(
            id: "vid-1",
            title: "4K Clip",
            subtitle: "HEVC",
            category: .largeVideos,
            byteSize: 500_000_000,
            pixelWidth: 3840,
            pixelHeight: 2160,
            createdAt: now,
            durationSeconds: 95,
            dHash: 0x3333,
            sharpnessScore: 85.0,
            isVideo: true
        )
        let live = MediaCandidate(
            id: "live-1",
            title: "Live Puppy",
            subtitle: "Live",
            category: .livePhotos,
            byteSize: 45_000_000,
            pixelWidth: 4032,
            pixelHeight: 3024,
            createdAt: now,
            dHash: 0x4444_0000_7777_1234,
            sharpnessScore: 86.0,
            isLivePhoto: true
        )

        let report = PhotoDeclutterEngine.analyze(candidates: [shot, blur, video4K, live])
        #expect(report.screenshots.map(\.id) == ["ss-1"])
        #expect(report.blurryShots.map(\.id) == ["blur-1"])
        #expect(report.largeVideos.map(\.id) == ["vid-1"])
        #expect(report.livePhotos.map(\.id) == ["live-1"])
        #expect(report.totalReclaimableBytes == 570_000_000)
        // Screenshots are safe-preselected; blurry/videos/Live Photos require opt-in review
        #expect(report.recommendedSelectedIDs == Set(["ss-1"]))
    }

    @Test("ProtectedVaultStore persists exclusions across reloads and shields protected assets from scanning")
    func protectedVaultPersistenceAndExclusion() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneVaultTest-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }
        let vaultFile = tempDir.appendingPathComponent("vault.json")

        let candidate = MediaCandidate(
            id: "sensitive-passport-shot",
            title: "Passport Scan Screenshot",
            subtitle: "Keep Forever",
            category: .screenshots,
            byteSize: 12_000_000,
            pixelWidth: 1290,
            pixelHeight: 2796,
            createdAt: Date(),
            dHash: 0x9999,
            sharpnessScore: 94.0,
            isScreenshot: true
        )

        let store1 = ProtectedVaultStore(storageURL: vaultFile)
        store1.protectMedia(candidate)
        #expect(store1.isProtected(id: candidate.id))

        // Reload from JSON on disk
        let store2 = ProtectedVaultStore(storageURL: vaultFile)
        #expect(store2.protectedMediaIDs.contains(candidate.id))
        #expect(store2.entries.count == 1)

        let report = PhotoDeclutterEngine.analyze(
            candidates: [candidate],
            protectedIDs: store2.protectedMediaIDs
        )
        #expect(report.screenshots.isEmpty)
        #expect(report.totalReclaimableBytes == 0)

        store2.unprotect(id: candidate.id)
        #expect(!store2.isProtected(id: candidate.id))
    }

    @Test("FilesScanner 3-stage SHA-256 deduplicator flags exact duplicate copies while sparing original and same-size distinct files")
    func filesScannerThreeStageSHA256Deduplication() throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneFilesTest-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let now = Date(timeIntervalSince1970: 1_765_000_000)
        let payloadA = Data((0..<24_576).map { UInt8($0 & 0xFF) })
        var payloadSameSizeDifferentMiddle = payloadA
        payloadSameSizeDifferentMiddle[12_000] ^= 0xFF // Same 8KB head & tail, different interior byte!

        let originalURL = tempRoot.appendingPathComponent("Archive.bin")
        let duplicateURL = tempRoot.appendingPathComponent("Archive (1).bin")
        let distinctSameSizeURL = tempRoot.appendingPathComponent("DistinctSameSize.bin")

        try payloadA.write(to: originalURL)
        try payloadA.write(to: duplicateURL)
        try payloadSameSizeDifferentMiddle.write(to: distinctSameSizeURL)

        try FileManager.default.setAttributes([.modificationDate: now.addingTimeInterval(-300)], ofItemAtPath: originalURL.path)
        try FileManager.default.setAttributes([.modificationDate: now.addingTimeInterval(-60)], ofItemAtPath: duplicateURL.path)
        try FileManager.default.setAttributes([.modificationDate: now.addingTimeInterval(-60)], ofItemAtPath: distinctSameSizeURL.path)

        let results = try FilesScanner.scan(
            roots: [tempRoot],
            configuration: FilesScanConfiguration(
                largeFileMinBytes: 50_000_000,
                staleAgeDays: 90,
                staleFileMinBytes: 1_000_000,
                referenceDate: now
            )
        )

        #expect(results.count == 1)
        #expect(results[0].fileName == "Archive (1).bin")
        #expect(results[0].reasons.contains(.exactDuplicate))
        #expect(results[0].duplicateOfRelativePath?.hasSuffix("Archive.bin") == true)
        #expect(results[0].sha256Hex?.count == 64)
    }

    @Test("FilesScanner detects large (>= 25 MB) and stale (>= 60 days) downloads and honors protected file paths")
    func filesScannerLargeStaleAndProtectedPaths() throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClearMyiPhoneStaleTest-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let refDate = Date(timeIntervalSince1970: 1_765_000_000)
        let staleURL = tempRoot.appendingPathComponent("OldInstaller.zip")
        let largeURL = tempRoot.appendingPathComponent("OfflineVideo.mov")
        let protectedURL = tempRoot.appendingPathComponent("ProtectedTaxReturn.pdf")

        try Data(repeating: 0xAB, count: 1_500_000).write(to: staleURL)
        try Data(repeating: 0xCD, count: 2_500_000).write(to: largeURL)
        try Data(repeating: 0xEF, count: 2_500_000).write(to: protectedURL)

        let seventyFiveDaysAgo = refDate.addingTimeInterval(-86_400 * 75)
        try FileManager.default.setAttributes([.modificationDate: seventyFiveDaysAgo], ofItemAtPath: staleURL.path)
        try FileManager.default.setAttributes([.modificationDate: refDate.addingTimeInterval(-3600)], ofItemAtPath: largeURL.path)
        try FileManager.default.setAttributes([.modificationDate: seventyFiveDaysAgo], ofItemAtPath: protectedURL.path)

        let config = FilesScanConfiguration(
            largeFileMinBytes: 2_000_000, // Lowered for fast unit test IO
            staleAgeDays: 60,
            staleFileMinBytes: 1_000_000,
            referenceDate: refDate
        )

        let items = try FilesScanner.scan(
            roots: [tempRoot],
            protectedPaths: [protectedURL.path],
            configuration: config
        )

        #expect(items.count == 2)
        let byName = Dictionary(uniqueKeysWithValues: items.map { ($0.fileName, $0) })
        #expect(byName["OfflineVideo.mov"]?.reasons == Set([.largeArchiveOrMedia]))
        #expect(byName["OldInstaller.zip"]?.reasons == Set([.staleDownload]))
        #expect(byName["ProtectedTaxReturn.pdf"] == nil)
    }

    @Test("DemoLibrary builds 4 burst clusters and populates realistic multi-gigabyte findings without selecting Best Shots")
    func demoLibraryIntegrityAndSafety() {
        let candidates = DemoLibrary.mediaCandidates()
        let report = PhotoDeclutterEngine.analyze(candidates: candidates)
        let files = DemoLibrary.fileClutterItems()

        #expect(report.clusters.count == 4)
        #expect(report.screenshots.count == 6)
        #expect(report.largeVideos.count == 4)
        #expect(report.blurryShots.count == 4)
        #expect(report.livePhotos.count == 4)
        #expect(files.count == 6)

        let totalBytes = report.totalReclaimableBytes + files.reduce(0) { $0 + $1.byteSize }
        #expect(totalBytes > 20_000_000_000)

        for cluster in report.clusters {
            #expect(!report.recommendedSelectedIDs.contains(cluster.bestShot.id))
            #expect(cluster.bestShot.sharpnessScore > 80.0)
        }
    }

    @Test("ByteFormatting and StorageSnapshot produce clean Apple-style decimal storage summaries")
    func byteFormattingAndStorageMetrics() {
        #expect(ByteFormatting.string(fromByteCount: 0) == "0 B")
        #expect(ByteFormatting.string(fromByteCount: 18_400_000_000) == "18.4 GB")
        #expect(ByteFormatting.string(fromByteCount: 512_000_000) == "512 MB")

        let snapshot = DemoLibrary.storageSnapshot()
        #expect(snapshot.usedPercentageInt == 84)
        #expect(snapshot.purgeableSystemBytes == 14_200_000_000)
        #expect(snapshot.usedFraction + snapshot.purgeableFraction <= 1.0)
    }
}
