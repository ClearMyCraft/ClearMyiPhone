import Foundation

public struct PhotoDeclutterReport: Sendable, Equatable {
    public let clusters: [SimilarityCluster]
    public let screenshots: [MediaCandidate]
    public let largeVideos: [MediaCandidate]
    public let blurryShots: [MediaCandidate]
    public let livePhotos: [MediaCandidate]
    public let recommendedSelectedIDs: Set<String>

    public init(
        clusters: [SimilarityCluster],
        screenshots: [MediaCandidate],
        largeVideos: [MediaCandidate],
        blurryShots: [MediaCandidate],
        livePhotos: [MediaCandidate],
        recommendedSelectedIDs: Set<String>
    ) {
        self.clusters = clusters
        self.screenshots = screenshots
        self.largeVideos = largeVideos
        self.blurryShots = blurryShots
        self.livePhotos = livePhotos
        self.recommendedSelectedIDs = recommendedSelectedIDs
    }

    public func candidates(for category: DeclutterCategory) -> [MediaCandidate] {
        switch category {
        case .similarBursts:
            return clusters.flatMap(\.redundantCopies)
        case .screenshots:
            return screenshots
        case .largeVideos:
            return largeVideos
        case .blurry:
            return blurryShots
        case .livePhotos:
            return livePhotos
        }
    }

    public func reclaimableBytes(for category: DeclutterCategory) -> Int64 {
        candidates(for: category).reduce(0) { $0 + $1.byteSize }
    }

    public var totalReclaimableBytes: Int64 {
        var seen = Set<String>()
        var sum: Int64 = 0
        for cat in DeclutterCategory.allCases {
            for item in candidates(for: cat) where seen.insert(item.id).inserted {
                sum += item.byteSize
            }
        }
        return sum
    }

    public var allFlaggedCandidatesByID: [String: MediaCandidate] {
        var map: [String: MediaCandidate] = [:]
        for cat in DeclutterCategory.allCases {
            for item in candidates(for: cat) {
                map[item.id] = item
            }
        }
        return map
    }
}

public struct PhotoDeclutterConfiguration: Sendable {
    public var maxBurstHammingDistance: Int
    public var maxExactDuplicateHammingDistance: Int
    public var maxBurstTimeWindowSeconds: TimeInterval
    /// A similar photo is preselected only when it was taken this close to the kept one. The same scene an hour
    /// later may show other people.
    public var maxPreselectedBurstGapSeconds: TimeInterval
    public var blurSharpnessThreshold: Double
    public var minimumLargeVideoBytes: Int64
    /// Screenshots newer than this are listed but not preselected: they are often tickets or codes still in use.
    public var minimumPreselectedScreenshotAgeDays: Int

    public init(
        maxBurstHammingDistance: Int = 10,
        maxExactDuplicateHammingDistance: Int = 3,
        maxBurstTimeWindowSeconds: TimeInterval = 4 * 3600,
        maxPreselectedBurstGapSeconds: TimeInterval = 10,
        blurSharpnessThreshold: Double = BlurAnalyzer.defaultSharpnessThreshold,
        minimumLargeVideoBytes: Int64 = 80_000_000,
        minimumPreselectedScreenshotAgeDays: Int = 30
    ) {
        self.maxBurstHammingDistance = maxBurstHammingDistance
        self.maxExactDuplicateHammingDistance = maxExactDuplicateHammingDistance
        self.maxBurstTimeWindowSeconds = maxBurstTimeWindowSeconds
        self.maxPreselectedBurstGapSeconds = maxPreselectedBurstGapSeconds
        self.blurSharpnessThreshold = blurSharpnessThreshold
        self.minimumLargeVideoBytes = minimumLargeVideoBytes
        self.minimumPreselectedScreenshotAgeDays = minimumPreselectedScreenshotAgeDays
    }
}

public enum PhotoDeclutterEngine {
    /// Whether two photos match each other directly, rather than through a chain of other photos.
    static func isDirectMatch(
        _ lhs: MediaCandidate,
        _ rhs: MediaCandidate,
        configuration: PhotoDeclutterConfiguration
    ) -> Bool {
        guard lhs.hasReliableHash, rhs.hasReliableHash else { return false }
        let distance = PerceptualHasher.hammingDistance(lhs.dHash, rhs.dHash)
        let timeDelta = abs(rhs.createdAt.timeIntervalSince(lhs.createdAt))
        if distance <= configuration.maxBurstHammingDistance && timeDelta <= configuration.maxBurstTimeWindowSeconds {
            return true
        }
        return distance <= configuration.maxExactDuplicateHammingDistance
            && PerceptualHasher.isInformative(lhs.dHash)
            && PerceptualHasher.isInformative(rhs.dHash)
    }

    /// Groups visually similar burst photos and saved duplicates, selecting the sharpest / highest-resolution
    /// photo in each cluster as `bestShot` ("Best Shot — Kept") and returning redundant copies for review.
    public static func clusterSimilarMedia(
        candidates: [MediaCandidate],
        protectedIDs: Set<String> = [],
        configuration: PhotoDeclutterConfiguration = PhotoDeclutterConfiguration()
    ) -> [SimilarityCluster] {
        let eligible = candidates
            .filter {
                !protectedIDs.contains($0.id) && !$0.isVideo && !$0.isScreenshot && !$0.isScreenRecording
                    && $0.hasReliableHash
            }
            .sorted {
                if $0.createdAt != $1.createdAt {
                    return $0.createdAt < $1.createdAt
                }
                return $0.id < $1.id
            }

        let n = eligible.count
        guard n >= 2 else { return [] }

        var parent = Array(0..<n)
        func find(_ x: Int) -> Int {
            var cur = x
            while parent[cur] != cur {
                parent[cur] = parent[parent[cur]]
                cur = parent[cur]
            }
            return cur
        }
        func union(_ a: Int, _ b: Int) {
            let ra = find(a)
            let rb = find(b)
            if ra != rb {
                parent[rb] = ra
            }
        }

        for i in 0..<n {
            for j in (i + 1)..<n {
                let lhs = eligible[i]
                let rhs = eligible[j]
                if isDirectMatch(lhs, rhs, configuration: configuration) {
                    union(i, j)
                }
            }
        }

        var groups: [Int: [MediaCandidate]] = [:]
        for idx in 0..<n {
            groups[find(idx), default: []].append(eligible[idx])
        }

        var clusters: [SimilarityCluster] = []
        for members in groups.values where members.count >= 2 {
            // Rank highest quality first; tie-break by larger byteSize, earlier capture date, then id.
            let ranked = members.sorted { lhs, rhs in
                if abs(lhs.qualityRankScore - rhs.qualityRankScore) > 0.001 {
                    return lhs.qualityRankScore > rhs.qualityRankScore
                }
                if lhs.pixelCount != rhs.pixelCount {
                    return lhs.pixelCount > rhs.pixelCount
                }
                if lhs.createdAt != rhs.createdAt {
                    return lhs.createdAt < rhs.createdAt
                }
                return lhs.id < rhs.id
            }

            guard let best = ranked.first else { continue }
            let copies = Array(ranked.dropFirst())
            var simMap: [String: Int] = [best.id: 100]
            for copy in copies {
                simMap[copy.id] = PerceptualHasher.similarityPercent(best.dHash, copy.dHash)
            }

            let earliest = members.map(\.createdAt).min() ?? best.createdAt
            let latest = members.map(\.createdAt).max() ?? best.createdAt
            let spanSeconds = Int(abs(latest.timeIntervalSince(earliest)).rounded())
            let windowText: String
            if spanSeconds <= 60 {
                windowText = "\(members.count) burst shots · \(max(1, spanSeconds))s span"
            } else if spanSeconds < 3600 {
                windowText = "\(members.count) similar shots · \(spanSeconds / 60)m span"
            } else {
                windowText = "\(members.count) duplicate copies"
            }

            clusters.append(
                SimilarityCluster(
                    id: "cluster-\(best.id)",
                    title: best.title,
                    capturedWindowDescription: windowText,
                    bestShot: best,
                    redundantCopies: copies,
                    similarityByCandidateID: simMap
                )
            )
        }

        return clusters.sorted { lhs, rhs in
            if lhs.reclaimableBytes != rhs.reclaimableBytes {
                return lhs.reclaimableBytes > rhs.reclaimableBytes
            }
            return lhs.id < rhs.id
        }
    }

    /// Runs the full on-device declutter categorization pipeline, honoring protected vault exclusions.
    public static func analyze(
        candidates: [MediaCandidate],
        protectedIDs: Set<String> = [],
        configuration: PhotoDeclutterConfiguration = PhotoDeclutterConfiguration(),
        referenceDate: Date = Date()
    ) -> PhotoDeclutterReport {
        let unprotected = candidates.filter { !protectedIDs.contains($0.id) }

        let clusters = clusterSimilarMedia(
            candidates: unprotected,
            protectedIDs: protectedIDs,
            configuration: configuration
        )
        let keptBestShotIDs = Set(clusters.map { $0.bestShot.id })
        let clusteredCopyIDs = Set(clusters.flatMap { $0.redundantCopies.map(\.id) })

        let screenshots = unprotected
            .filter { $0.isScreenshot || $0.isScreenRecording || $0.category == .screenshots }
            .sorted { $0.byteSize > $1.byteSize }

        let largeVideos = unprotected
            .filter {
                !$0.isScreenRecording &&
                (($0.isVideo && $0.byteSize >= configuration.minimumLargeVideoBytes) || $0.category == .largeVideos)
            }
            .sorted { $0.byteSize > $1.byteSize }

        let blurryShots = unprotected
            .filter { item in
                !item.isVideo &&
                !item.isScreenshot &&
                !item.isScreenRecording &&
                !keptBestShotIDs.contains(item.id) &&
                !clusteredCopyIDs.contains(item.id) &&
                (BlurAnalyzer.isBlurry(sharpnessScore: item.sharpnessScore, threshold: configuration.blurSharpnessThreshold)
                 || item.category == .blurry)
            }
            .sorted { $0.sharpnessScore < $1.sharpnessScore }

        let livePhotos = unprotected
            .filter { item in
                item.isLivePhoto &&
                !keptBestShotIDs.contains(item.id) &&
                !clusteredCopyIDs.contains(item.id)
            }
            .sorted { $0.byteSize > $1.byteSize }

        var preselected = Set<String>()
        // Clusters can chain (A matches B, B matches C), so only copies that match the kept photo itself are
        // preselected. The rest stay in the group for the user to decide.
        for cluster in clusters {
            for copy in cluster.redundantCopies {
                let gap = abs(copy.createdAt.timeIntervalSince(cluster.bestShot.createdAt))
                if !copy.isFavorite,
                   gap <= configuration.maxPreselectedBurstGapSeconds,
                   isDirectMatch(cluster.bestShot, copy, configuration: configuration) {
                    preselected.insert(copy.id)
                }
            }
        }
        // Screen recordings are recognised by shape alone, so they are never preselected.
        let screenshotCutoff = referenceDate.addingTimeInterval(
            -86_400 * TimeInterval(configuration.minimumPreselectedScreenshotAgeDays)
        )
        for shot in screenshots
        where shot.isScreenshot && !shot.isFavorite && shot.createdAt <= screenshotCutoff {
            preselected.insert(shot.id)
        }

        return PhotoDeclutterReport(
            clusters: clusters,
            screenshots: screenshots,
            largeVideos: largeVideos,
            blurryShots: blurryShots,
            livePhotos: livePhotos,
            recommendedSelectedIDs: preselected
        )
    }
}
