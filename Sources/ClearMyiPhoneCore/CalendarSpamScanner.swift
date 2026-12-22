import Foundation

public struct CalendarRecord: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let title: String
    public let sourceTitle: String
    public let isSubscribed: Bool
    public let allowsContentModifications: Bool

    public init(
        id: String,
        title: String,
        sourceTitle: String,
        isSubscribed: Bool,
        allowsContentModifications: Bool
    ) {
        self.id = id
        self.title = title
        self.sourceTitle = sourceTitle
        self.isSubscribed = isSubscribed
        self.allowsContentModifications = allowsContentModifications
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        DemoLocalization.localizedCalendarTitle(id: id, fallback: title, locale: locale)
    }
}

public struct CalendarEventRecord: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let calendarID: String
    public let calendarTitle: String
    public let isSubscribedCalendar: Bool
    public let allowsCalendarModifications: Bool
    public let title: String
    public let notes: String?
    public let urlString: String?
    public let location: String?
    public let startDate: Date
    public let hasDailyHighFrequencyRecurrence: Bool

    public init(
        id: String,
        calendarID: String,
        calendarTitle: String,
        isSubscribedCalendar: Bool,
        allowsCalendarModifications: Bool,
        title: String,
        notes: String? = nil,
        urlString: String? = nil,
        location: String? = nil,
        startDate: Date,
        hasDailyHighFrequencyRecurrence: Bool = false
    ) {
        self.id = id
        self.calendarID = calendarID
        self.calendarTitle = calendarTitle
        self.isSubscribedCalendar = isSubscribedCalendar
        self.allowsCalendarModifications = allowsCalendarModifications
        self.title = title
        self.notes = notes
        self.urlString = urlString
        self.location = location
        self.startDate = startDate
        self.hasDailyHighFrequencyRecurrence = hasDailyHighFrequencyRecurrence
    }

    public func localizedTitle(in locale: AppLocale) -> String {
        DemoLocalization.localizedEventTitle(id: id, fallback: title, locale: locale)
    }

    public func localizedCalendarTitle(in locale: AppLocale) -> String {
        DemoLocalization.localizedCalendarTitle(id: calendarID, fallback: calendarTitle, locale: locale)
    }
}

public enum CalendarSpamReason: String, CaseIterable, Codable, Sendable, Hashable {
    case scarewareOrPhishingKeyword
    case suspiciousLinkDomain
    case unfamiliarSubscribedCalendar
    case highFrequencyDailySpamAlert

    public var badgeTitle: String {
        localizedBadgeTitle(in: .en)
    }

    public func localizedBadgeTitle(in locale: AppLocale) -> String {
        switch self {
        case .scarewareOrPhishingKeyword:
            return AppLocalizer.string(.calendarReasonScarewareBadge, locale: locale)
        case .suspiciousLinkDomain:
            return AppLocalizer.string(.calendarReasonSuspiciousDomainBadge, locale: locale)
        case .unfamiliarSubscribedCalendar:
            return AppLocalizer.string(.calendarReasonRogueSubscribedBadge, locale: locale)
        case .highFrequencyDailySpamAlert:
            return AppLocalizer.string(.calendarReasonDailySpamBadge, locale: locale)
        }
    }
}

public struct CalendarSpamFinding: Identifiable, Hashable, Sendable {
    public let id: String
    public let event: CalendarEventRecord
    public let reasons: Set<CalendarSpamReason>
    public let matchedIndicator: String
    public let matchedKeyword: String?
    public let matchedHost: String?

    public init(
        event: CalendarEventRecord,
        reasons: Set<CalendarSpamReason>,
        matchedIndicator: String,
        matchedKeyword: String? = nil,
        matchedHost: String? = nil
    ) {
        self.id = event.id
        self.event = event
        self.reasons = reasons
        self.matchedIndicator = matchedIndicator
        self.matchedKeyword = matchedKeyword
        self.matchedHost = matchedHost
    }

    public var canRemoveDirectly: Bool {
        event.allowsCalendarModifications
    }

    public func localizedMatchedIndicator(in locale: AppLocale) -> String {
        if let matchedKeyword, !matchedKeyword.isEmpty {
            return AppLocalizer.format(.calendarMatchedKeywordIndicator, locale: locale, matchedKeyword)
        }
        if let matchedHost, !matchedHost.isEmpty {
            return AppLocalizer.format(.calendarPhishingTLDIndicator, locale: locale, matchedHost)
        }
        if reasons.contains(.unfamiliarSubscribedCalendar) {
            return AppLocalizer.format(
                .calendarSubscribedIndicator,
                locale: locale,
                event.localizedCalendarTitle(in: locale)
            )
        }
        if reasons.contains(.highFrequencyDailySpamAlert) {
            return AppLocalizer.string(.calendarDailyAlertIndicator, locale: locale)
        }
        return matchedIndicator
    }
}

public struct CalendarSpamReport: Sendable, Equatable {
    public let suspiciousSubscribedCalendars: [CalendarRecord]
    public let flaggedEvents: [CalendarSpamFinding]

    public init(
        suspiciousSubscribedCalendars: [CalendarRecord],
        flaggedEvents: [CalendarSpamFinding]
    ) {
        self.suspiciousSubscribedCalendars = suspiciousSubscribedCalendars
        self.flaggedEvents = flaggedEvents
    }

    public var removableEvents: [CalendarSpamFinding] {
        flaggedEvents.filter(\.canRemoveDirectly)
    }

    public var readOnlySubscriptionEvents: [CalendarSpamFinding] {
        flaggedEvents.filter { !$0.canRemoveDirectly }
    }

    public var totalThreatCount: Int {
        flaggedEvents.count + suspiciousSubscribedCalendars.count
    }
}

/// On-device heuristic detector for rogue `.ics` calendar subscriptions, fake security scareware alerts, and phishing links.
public enum CalendarSpamScanner {
    /// Phrases that only make sense in spam.
    private static let scarewareKeywords: [String] = [
        "iphone security",
        "system warning",
        "system protection",
        "device protection",
        "tap to clean",
        "clean your iphone",
        "iphone is hacked",
        "claim your prize",
        "you won",
        "lucky winner",
        "free reward",
        "bitcoin payout",
        "crypto reward",
        "btc transfer",
        "action required immediately"
    ]

    /// Words that also turn up in ordinary events ("Flu virus vaccine", "Malware training"). They count only when
    /// the event has another sign of spam: a link, a daily repeat, or a subscribed calendar.
    private static let ambiguousKeywords: [String] = [
        "virus",
        "infected",
        "malware",
        "trojan",
        "security alert",
        "security warning",
        "account suspended",
        "warranty expired"
    ]

    private static let suspiciousTLDs: [String] = [
        ".xyz", ".top", ".click", ".loan", ".work", ".gq", ".tk", ".ml", ".cf", ".buzz", ".icu", ".monster", ".rest"
    ]

    private static let trustedSubscriptionKeywords: [String] = [
        "holidays", "us holidays", "uk holidays", "birthdays", "siri", "sports", "apple", "school", "university"
    ]

    public static func analyze(
        calendars: [CalendarRecord],
        events: [CalendarEventRecord]
    ) -> CalendarSpamReport {
        var flaggedEvents: [CalendarSpamFinding] = []
        var suspiciousCalendarIDs = Set<String>()

        for cal in calendars where cal.isSubscribed {
            let lowerTitle = "\(cal.title) \(cal.sourceTitle)".lowercased()
            let matchesTrusted = trustedSubscriptionKeywords.contains { lowerTitle.contains($0) }
            let hasKeyword = (scarewareKeywords + ambiguousKeywords).contains { lowerTitle.contains($0) }
            if hasKeyword || !matchesTrusted {
                suspiciousCalendarIDs.insert(cal.id)
            }
        }

        // Deduplicate recurring instances with same calendarID + title so 365 daily spam instances display cleanly
        var seenRecurringSignature = Set<String>()

        for event in events {
            let signature = "\(event.calendarID)|\(event.title.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))"
            if event.hasDailyHighFrequencyRecurrence && !seenRecurringSignature.insert(signature).inserted {
                continue
            }

            var reasons = Set<CalendarSpamReason>()
            var matchedIndicator = ""
            var hitKeyword: String?
            var hitHost: String?

            let combinedText = [
                event.title,
                event.notes ?? "",
                event.location ?? "",
                event.urlString ?? ""
            ].joined(separator: " ").lowercased()

            let hasSupportingSignal = event.isSubscribedCalendar
                || event.hasDailyHighFrequencyRecurrence
                || combinedText.contains("http://")
                || combinedText.contains("https://")
            let keywordsInPlay = hasSupportingSignal ? scarewareKeywords + ambiguousKeywords : scarewareKeywords

            if let hit = keywordsInPlay.first(where: { combinedText.contains($0) }) {
                reasons.insert(.scarewareOrPhishingKeyword)
                hitKeyword = hit
                matchedIndicator = AppLocalizer.format(.calendarMatchedKeywordIndicator, locale: .en, hit)
            }

            if let sketchyHost = detectSuspiciousDomain(in: combinedText, explicitURL: event.urlString) {
                reasons.insert(.suspiciousLinkDomain)
                hitHost = sketchyHost
                if matchedIndicator.isEmpty {
                    matchedIndicator = AppLocalizer.format(.calendarPhishingTLDIndicator, locale: .en, sketchyHost)
                }
            }

            if event.isSubscribedCalendar && suspiciousCalendarIDs.contains(event.calendarID) {
                if !reasons.isEmpty || event.hasDailyHighFrequencyRecurrence || (event.urlString?.isEmpty == false) {
                    reasons.insert(.unfamiliarSubscribedCalendar)
                    if matchedIndicator.isEmpty {
                        matchedIndicator = AppLocalizer.format(.calendarSubscribedIndicator, locale: .en, event.calendarTitle)
                    }
                }
            }

            if event.hasDailyHighFrequencyRecurrence && (!reasons.isEmpty || event.isSubscribedCalendar || (event.urlString?.isEmpty == false)) {
                reasons.insert(.highFrequencyDailySpamAlert)
                if matchedIndicator.isEmpty {
                    matchedIndicator = AppLocalizer.string(.calendarDailyAlertIndicator, locale: .en)
                }
            }

            if !reasons.isEmpty {
                suspiciousCalendarIDs.insert(event.calendarID)
                flaggedEvents.append(
                    CalendarSpamFinding(
                        event: event,
                        reasons: reasons,
                        matchedIndicator: matchedIndicator,
                        matchedKeyword: hitKeyword,
                        matchedHost: hitHost
                    )
                )
            }
        }

        let flaggedSubscribedCals = calendars.filter { cal in
            cal.isSubscribed && suspiciousCalendarIDs.contains(cal.id)
        }

        return CalendarSpamReport(
            suspiciousSubscribedCalendars: flaggedSubscribedCals,
            flaggedEvents: flaggedEvents
        )
    }

    private static func detectSuspiciousDomain(in combinedLowerText: String, explicitURL: String?) -> String? {
        var candidateURLs: [String] = []
        if let explicitURL, !explicitURL.isEmpty {
            candidateURLs.append(explicitURL.lowercased())
        }

        let tokens = combinedLowerText.components(separatedBy: .whitespacesAndNewlines)
        for token in tokens where token.contains("http://") || token.contains("https://") || token.contains("www.") {
            candidateURLs.append(token)
        }

        for raw in candidateURLs {
            let trimmed = raw.trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?)<>\"'"))
            let host: String
            if let url = URL(string: trimmed), let h = url.host?.lowercased() {
                host = h
            } else {
                host = trimmed
            }
            if host.contains("xn--") {
                return host
            }
            for tld in suspiciousTLDs {
                if host.hasSuffix(tld) || host.contains("\(tld)/") || host.contains("\(tld)?") {
                    return host
                }
            }
        }
        return nil
    }
}
