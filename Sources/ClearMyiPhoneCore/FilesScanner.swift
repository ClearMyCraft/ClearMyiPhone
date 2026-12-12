import CryptoKit
import Foundation

public struct FilesScanConfiguration: Sendable {
    public var largeFileMinBytes: Int64
    public var oversizedImageMinBytes: Int64
    public var staleAgeDays: Int
    public var staleFileMinBytes: Int64
    public var referenceDate: Date

    public init(
        largeFileMinBytes: Int64 = 25_000_000,
        oversizedImageMinBytes: Int64 = ImageSqueezer.defaultOversizedPhotoMinBytes,
        staleAgeDays: Int = 60,
        staleFileMinBytes: Int64 = 1_000_000,
        referenceDate: Date = Date()
    ) {
        self.largeFileMinBytes = largeFileMinBytes
        self.oversizedImageMinBytes = oversizedImageMinBytes
        self.staleAgeDays = staleAgeDays
        self.staleFileMinBytes = staleFileMinBytes
        self.referenceDate = referenceDate
    }
}

/// Scans user-selected `On My iPhone` / `Downloads` folders for large files, stale downloads, and exact SHA-256 duplicates.
public enum FilesScanner {
    private struct DiscoveredFile {
        let url: URL
        let normalizedPath: String
        let relativePath: String
        let fileName: String
        let byteSize: Int64
        let modifiedAt: Date
    }

    public static func scan(
        roots: [URL],
        protectedPaths: Set<String> = [],
        configuration: FilesScanConfiguration = FilesScanConfiguration()
    ) throws -> [FileClutterItem] {
        let normalizedProtected = Set(protectedPaths.map { URL(fileURLWithPath: $0).standardizedFileURL.path })
        let fm = FileManager.default
        let resourceKeys: Set<URLResourceKey> = [
            .isRegularFileKey,
            .isDirectoryKey,
            .fileSizeKey,
            .contentModificationDateKey,
            .isHiddenKey
        ]

        var discovered: [DiscoveredFile] = []
        var seenPaths = Set<String>()

        for root in roots {
            let rootStd = root.standardizedFileURL
            let rootPrefix = rootStd.path.hasSuffix("/") ? rootStd.path : rootStd.path + "/"

            guard let enumerator = fm.enumerator(
                at: rootStd,
                includingPropertiesForKeys: Array(resourceKeys),
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            ) else {
                continue
            }

            for case let fileURL as URL in enumerator {
                let stdURL = fileURL.standardizedFileURL
                let stdPath = stdURL.path
                guard !normalizedProtected.contains(stdPath),
                      seenPaths.insert(stdPath).inserted
                else {
                    continue
                }

                let values = try? stdURL.resourceValues(forKeys: resourceKeys)
                guard values?.isRegularFile == true else { continue }
                let size = Int64(values?.fileSize ?? 0)
                guard size > 0 else { continue }
                let modified = values?.contentModificationDate ?? configuration.referenceDate
                let relative: String
                if stdPath.hasPrefix(rootPrefix) {
                    relative = "\(rootStd.lastPathComponent)/\(stdPath.dropFirst(rootPrefix.count))"
                } else {
                    relative = stdURL.lastPathComponent
                }

                discovered.append(
                    DiscoveredFile(
                        url: stdURL,
                        normalizedPath: stdPath,
                        relativePath: relative,
                        fileName: stdURL.lastPathComponent,
                        byteSize: size,
                        modifiedAt: modified
                    )
                )
            }
        }

        // 3-Stage Exact Duplicate Detection:
        // Stage 1: Exact byteSize bucket (> 1 file)
        var bySize: [Int64: [DiscoveredFile]] = [:]
        for file in discovered {
            bySize[file.byteSize, default: []].append(file)
        }

        // Map from duplicate normalizedPath -> (sha256Hex, originalRelativePath)
        var duplicateInfoByPath: [String: (hash: String, originalRel: String)] = [:]

        for (_, sameSizeFiles) in bySize where sameSizeFiles.count >= 2 {
            // Stage 2: Fast 16 KB head+tail pre-fingerprint
            var byEdgeFingerprint: [String: [DiscoveredFile]] = [:]
            for file in sameSizeFiles {
                if let edge = try? headTailFingerprint(for: file.url, fileSize: file.byteSize) {
                    byEdgeFingerprint[edge, default: []].append(file)
                }
            }

            // Stage 3: Full streaming SHA-256 only when edge fingerprint collides
            for (_, edgeCollisions) in byEdgeFingerprint where edgeCollisions.count >= 2 {
                var byFullHash: [String: [DiscoveredFile]] = [:]
                for file in edgeCollisions {
                    if let full = try? fullSHA256Hex(for: file.url) {
                        byFullHash[full, default: []].append(file)
                    }
                }

                for (fullHash, exactMatches) in byFullHash where exactMatches.count >= 2 {
                    // Keep the earliest-modified / shortest-path file as the untouched original
                    let sortedMatches = exactMatches.sorted { lhs, rhs in
                        if lhs.modifiedAt != rhs.modifiedAt {
                            return lhs.modifiedAt < rhs.modifiedAt
                        }
                        if lhs.relativePath.count != rhs.relativePath.count {
                            return lhs.relativePath.count < rhs.relativePath.count
                        }
                        return lhs.normalizedPath < rhs.normalizedPath
                    }
                    guard let keeper = sortedMatches.first else { continue }
                    for redundant in sortedMatches.dropFirst() {
                        duplicateInfoByPath[redundant.normalizedPath] = (fullHash, keeper.relativePath)
                    }
                }
            }
        }

        let staleThresholdSeconds = TimeInterval(configuration.staleAgeDays) * 86_400.0
        var results: [FileClutterItem] = []

        for file in discovered {
            var reasons = Set<FileClutterReason>()
            if file.byteSize >= configuration.largeFileMinBytes {
                reasons.insert(.largeArchiveOrMedia)
            }
            if file.byteSize > configuration.oversizedImageMinBytes &&
                ImageSqueezer.isSupportedImageExtension(file.url.pathExtension) {
                reasons.insert(.oversizedImage)
            }
            let ageSeconds = configuration.referenceDate.timeIntervalSince(file.modifiedAt)
            if ageSeconds >= staleThresholdSeconds && file.byteSize >= configuration.staleFileMinBytes {
                reasons.insert(.staleDownload)
            }
            let dup = duplicateInfoByPath[file.normalizedPath]
            if dup != nil {
                reasons.insert(.exactDuplicate)
            }

            guard !reasons.isEmpty else { continue }
            results.append(
                FileClutterItem(
                    id: file.normalizedPath,
                    url: file.url,
                    relativePath: file.relativePath,
                    fileName: file.fileName,
                    byteSize: file.byteSize,
                    modifiedAt: file.modifiedAt,
                    reasons: reasons,
                    sha256Hex: dup?.hash,
                    duplicateOfRelativePath: dup?.originalRel
                )
            )
        }

        return results.sorted { lhs, rhs in
            if lhs.byteSize != rhs.byteSize {
                return lhs.byteSize > rhs.byteSize
            }
            return lhs.relativePath < rhs.relativePath
        }
    }

    public static func fullSHA256Hex(for url: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        while true {
            let chunk = try handle.read(upToCount: 64 * 1024) ?? Data()
            if chunk.isEmpty { break }
            hasher.update(data: chunk)
        }
        let digest = hasher.finalize()
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private static func headTailFingerprint(for url: URL, fileSize: Int64) throws -> String {
        let sampleSize = 8 * 1024
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }

        var hasher = SHA256()
        let head = try handle.read(upToCount: sampleSize) ?? Data()
        hasher.update(data: head)

        if fileSize > Int64(sampleSize) {
            let tailOffset = UInt64(max(Int64(0), fileSize - Int64(sampleSize)))
            try handle.seek(toOffset: tailOffset)
            let tail = try handle.read(upToCount: sampleSize) ?? Data()
            hasher.update(data: tail)
        }

        let digest = hasher.finalize()
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
