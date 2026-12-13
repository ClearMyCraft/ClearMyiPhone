import Foundation

public enum SwipeDeckFilter: Hashable, Sendable, Identifiable {
    case recent
    case month(id: String, label: String)
    case similarBursts
    case screenshots

    public var id: String {
        switch self {
        case .recent: return "recent"
        case .month(let id, _): return "month-\(id)"
        case .similarBursts: return "similar"
        case .screenshots: return "screenshots"
        }
    }

    public var title: String {
        localizedTitle(in: .en)
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        switch self {
        case .recent:
            return AppLocalizer.string(.swipeFilterRecent, locale: locale)
        case .month(let monthID, let fallbackLabel):
            return SwipeDeclutterEngine.localizedMonthLabel(monthID: monthID, fallback: fallbackLabel, locale: locale)
        case .similarBursts:
            return AppLocalizer.string(.catSimilarTitle, locale: locale)
        case .screenshots:
            return AppLocalizer.string(.swipeFilterScreenshots, locale: locale)
        }
    }

    public var symbolName: String {
        switch self {
        case .recent: return "clock.fill"
        case .month: return "calendar"
        case .similarBursts: return "photo.stack.fill"
        case .screenshots: return "camera.viewfinder"
        }
    }
}

public struct SwipeMonthBucket: Identifiable, Hashable, Sendable {
    public let id: String
    public let label: String
    public let count: Int
    public let totalBytes: Int64

    public init(id: String, label: String, count: Int, totalBytes: Int64) {
        self.id = id
        self.label = label
        self.count = count
        self.totalBytes = totalBytes
    }
}

public enum SwipeDecisionKind: String, Codable, Sendable, Equatable {
    case keep
    case stageTrash
}

public struct SwipeDecisionEntry: Identifiable, Hashable, Sendable {
    public let id: String
    public let candidate: MediaCandidate
    public let decision: SwipeDecisionKind

    public init(candidate: MediaCandidate, decision: SwipeDecisionKind) {
        self.id = candidate.id
        self.candidate = candidate
        self.decision = decision
    }
}

/// Pure Swift 6 state machine for high-frame-rate card-swipe photo decluttering with 1-tap Undo and Staged Savings math.
public struct SwipeDeclutterEngine: Sendable {
    public private(set) var allCandidates: [MediaCandidate]
    public private(set) var filter: SwipeDeckFilter
    public private(set) var deck: [MediaCandidate] = []
    public private(set) var history: [SwipeDecisionEntry] = []
    public private(set) var stagedTrashByID: [String: MediaCandidate] = [:]
    public private(set) var keptIDs: Set<String> = []
    public private(set) var committedDeletedIDs: Set<String> = []
    public private(set) var protectedIDs: Set<String>

    public init(
        candidates: [MediaCandidate],
        protectedIDs: Set<String> = [],
        initialFilter: SwipeDeckFilter = .recent
    ) {
        self.allCandidates = candidates
        self.protectedIDs = protectedIDs
        self.filter = initialFilter
        rebuildDeck()
    }

    public static func localizedMonthLabel(
        monthID: String,
        fallback: String,
        locale: AppLocale,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> String {
        let parts = monthID.split(separator: "-")
        guard parts.count == 2,
              let year = Int(parts[0]),
              let month = Int(parts[1]),
              let date = calendar.date(from: DateComponents(year: year, month: month, day: 15))
        else {
            return fallback
        }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = locale.foundationLocale
        formatter.setLocalizedDateFormatFromTemplate("MMMyyyy")
        return formatter.string(from: date)
    }

    public static func monthBuckets(
        from candidates: [MediaCandidate],
        protectedIDs: Set<String> = [],
        calendar: Calendar = Calendar(identifier: .gregorian),
        locale: AppLocale = .en
    ) -> [SwipeMonthBucket] {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = locale.foundationLocale
        formatter.setLocalizedDateFormatFromTemplate("MMMyyyy")

        struct Acc {
            var label: String
            var count: Int
            var bytes: Int64
        }
        var grouped: [String: Acc] = [:]

        for item in candidates where !protectedIDs.contains(item.id) {
            let comps = calendar.dateComponents([.year, .month], from: item.createdAt)
            guard let year = comps.year, let month = comps.month else { continue }
            let key = String(format: "%04d-%02d", year, month)
            let label = formatter.string(from: item.createdAt)
            var cur = grouped[key] ?? Acc(label: label, count: 0, bytes: 0)
            cur.count += 1
            cur.bytes += item.byteSize
            grouped[key] = cur
        }

        return grouped
            .map { SwipeMonthBucket(id: $0.key, label: $0.value.label, count: $0.value.count, totalBytes: $0.value.bytes) }
            .sorted { $0.id > $1.id }
    }

    public static func monthKey(for date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> String {
        let comps = calendar.dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", comps.year ?? 1970, comps.month ?? 1)
    }

    public var currentCard: MediaCandidate? {
        deck.first
    }

    public var nextCard: MediaCandidate? {
        deck.count > 1 ? deck[1] : nil
    }

    public var remainingCount: Int {
        deck.count
    }

    public var stagedTrashCandidates: [MediaCandidate] {
        history
            .filter { $0.decision == .stageTrash && stagedTrashByID[$0.candidate.id] != nil }
            .map(\.candidate)
    }

    public var stagedTrashCount: Int {
        stagedTrashByID.count
    }

    public var stagedSavingsBytes: Int64 {
        stagedTrashByID.values.reduce(0) { $0 + $1.byteSize }
    }

    public var canUndo: Bool {
        !history.isEmpty
    }

    public mutating func updateCandidates(_ candidates: [MediaCandidate], protectedIDs: Set<String>) {
        self.allCandidates = candidates
        self.protectedIDs = protectedIDs
        for pid in protectedIDs {
            stagedTrashByID.removeValue(forKey: pid)
        }
        rebuildDeck()
    }

    public mutating func setFilter(_ newFilter: SwipeDeckFilter) {
        self.filter = newFilter
        rebuildDeck()
    }

    /// Swipe left: stages the top card for Trash without deleting anything until user confirms batch commit.
    @discardableResult
    public mutating func swipeLeftStageTrash() -> MediaCandidate? {
        guard !deck.isEmpty else { return nil }
        let card = deck.removeFirst()
        keptIDs.remove(card.id)
        stagedTrashByID[card.id] = card
        history.append(SwipeDecisionEntry(candidate: card, decision: .stageTrash))
        return card
    }

    /// Swipe right: marks the top card as Kept.
    @discardableResult
    public mutating func swipeRightKeep() -> MediaCandidate? {
        guard !deck.isEmpty else { return nil }
        let card = deck.removeFirst()
        stagedTrashByID.removeValue(forKey: card.id)
        keptIDs.insert(card.id)
        history.append(SwipeDecisionEntry(candidate: card, decision: .keep))
        return card
    }

    /// 1-tap Undo: pops the most recent Keep/Trash swipe decision and restores the card to the top of the active deck.
    @discardableResult
    public mutating func undoLastDecision() -> SwipeDecisionEntry? {
        guard let last = history.popLast() else { return nil }
        switch last.decision {
        case .stageTrash:
            stagedTrashByID.removeValue(forKey: last.candidate.id)
        case .keep:
            keptIDs.remove(last.candidate.id)
        }
        if matchesActiveFilter(last.candidate) && !protectedIDs.contains(last.candidate.id) && !committedDeletedIDs.contains(last.candidate.id) {
            deck.insert(last.candidate, at: 0)
        }
        return last
    }

    public mutating func unstageFromTrash(id: String) {
        stagedTrashByID.removeValue(forKey: id)
        history.removeAll { $0.candidate.id == id && $0.decision == .stageTrash }
        rebuildDeck()
    }

    /// Commits all staged Trash items (after user confirms iOS Recently Deleted move) and clears the staged queue.
    public mutating func markStagedCommitted() -> [MediaCandidate] {
        let committed = stagedTrashCandidates
        for item in committed {
            committedDeletedIDs.insert(item.id)
            stagedTrashByID.removeValue(forKey: item.id)
        }
        history.removeAll { committedDeletedIDs.contains($0.candidate.id) }
        rebuildDeck()
        return committed
    }

    private mutating func rebuildDeck() {
        let decidedIDs = Set(stagedTrashByID.keys).union(keptIDs).union(committedDeletedIDs).union(protectedIDs)
        deck = allCandidates
            .filter { !decidedIDs.contains($0.id) && matchesActiveFilter($0) }
            .sorted {
                if $0.createdAt != $1.createdAt {
                    return $0.createdAt > $1.createdAt
                }
                return $0.id < $1.id
            }
    }

    private func matchesActiveFilter(_ item: MediaCandidate) -> Bool {
        switch filter {
        case .recent:
            return true
        case .month(let monthID, _):
            return Self.monthKey(for: item.createdAt) == monthID
        case .similarBursts:
            return item.category == .similarBursts
        case .screenshots:
            return item.isScreenshot || item.isScreenRecording || item.category == .screenshots
        }
    }
}
