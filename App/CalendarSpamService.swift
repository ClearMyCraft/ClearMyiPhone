import EventKit
import Foundation
import ClearMyiPhoneCore

/// Local EventKit bridge scanning calendars for rogue subscriptions, scareware alerts, and phishing links.
public final class CalendarSpamService: @unchecked Sendable {
    public static let shared = CalendarSpamService()
    private let store = EKEventStore()

    private init() {}

    public func authorizationStatus() -> EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    public func requestFullAccess() async -> Bool {
        (try? await store.requestFullAccessToEvents()) ?? false
    }

    public func scanLocalCalendars() -> CalendarSpamReport {
        let ekCalendars = store.calendars(for: .event)
        let calendarRecords: [CalendarRecord] = ekCalendars.map { cal in
            CalendarRecord(
                id: cal.calendarIdentifier,
                title: cal.title,
                sourceTitle: cal.source?.title ?? "",
                isSubscribed: cal.type == .subscription,
                allowsContentModifications: cal.allowsContentModifications
            )
        }

        let now = Date()
        let startWindow = now.addingTimeInterval(-86_400 * 90)
        let endWindow = now.addingTimeInterval(86_400 * 365)
        let predicate = store.predicateForEvents(withStart: startWindow, end: endWindow, calendars: ekCalendars)
        let ekEvents = store.events(matching: predicate)

        let eventRecords: [CalendarEventRecord] = ekEvents.map { ev in
            let hasDailySpamRule = (ev.recurrenceRules ?? []).contains { rule in
                rule.frequency == .daily && rule.interval <= 2
            }
            return CalendarEventRecord(
                id: ev.eventIdentifier ?? UUID().uuidString,
                calendarID: ev.calendar.calendarIdentifier,
                calendarTitle: ev.calendar.title,
                isSubscribedCalendar: ev.calendar.type == .subscription,
                allowsCalendarModifications: ev.calendar.allowsContentModifications,
                title: ev.title ?? "",
                notes: ev.notes,
                urlString: ev.url?.absoluteString,
                location: ev.location,
                startDate: ev.startDate ?? now,
                hasDailyHighFrequencyRecurrence: hasDailySpamRule
            )
        }

        return CalendarSpamScanner.analyze(calendars: calendarRecords, events: eventRecords)
    }

    /// Batch-removes removable spam events (including future recurring instances) locally via `EKEventStore`.
    public func removeSpamEvents(identifiers: [String]) throws -> Int {
        var removed = 0
        for id in identifiers {
            if let ev = store.event(withIdentifier: id), ev.calendar.allowsContentModifications {
                try store.remove(ev, span: .futureEvents, commit: false)
                removed += 1
            }
        }
        if removed > 0 {
            try store.commit()
        }
        return removed
    }
}
