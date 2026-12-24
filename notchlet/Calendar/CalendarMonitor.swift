import EventKit
import SwiftUI

struct CalendarStatus {
    let isAllowed: Bool
    let next: CalendarEvent?
    let month: [CalendarEvent]
}

@MainActor
final class CalendarMonitor {
    private let store = EKEventStore()
    private let minutesToJoinLate = 5.0
    private let onChange: (CalendarStatus) -> Void
    private var month = CalendarMonth()
    private var monthEvents: [CalendarEvent] = []
    private var isAllowed = false
    private var tasks: [Task<Void, Never>] = []

    init(onChange: @escaping (CalendarStatus) -> Void) {
        self.onChange = onChange
    }

    func start() {
        Task {
            isAllowed = (try? await store.requestFullAccessToEvents()) ?? false
            loadMonth()
            if isAllowed {
                watchCalendar()
            }
        }
    }

    func show(_ month: CalendarMonth) {
        self.month = month
        loadMonth()
    }

    private func watchCalendar() {
        let everyMinute = Task { [weak self] in
            while !Task.isCancelled {
                let secondsIntoMinute = Date.now.timeIntervalSince1970.truncatingRemainder(dividingBy: 60)
                try? await Task.sleep(for: .seconds(60 - secondsIntoMinute))
                self?.update()
            }
        }
        let onCalendarEdit = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .EKEventStoreChanged) {
                self?.loadMonth()
            }
        }
        tasks = [everyMinute, onCalendarEdit]
    }

    private func loadMonth() {
        monthEvents = isAllowed ? events(from: month.start, to: month.end).map(calendarEvent) : []
        update()
    }

    private func update() {
        onChange(CalendarStatus(
            isAllowed: isAllowed,
            next: isAllowed ? nextEvent(after: .now) : nil,
            month: monthEvents
        ))
    }

    private func events(from start: Date, to end: Date) -> [EKEvent] {
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        return store.events(matching: predicate).filter { $0.status != .canceled && !isDeclined($0) }
    }

    private func nextEvent(after now: Date) -> CalendarEvent? {
        events(from: now, to: now.addingTimeInterval(24 * 60 * 60))
            .filter { !$0.isAllDay && isNext($0, at: now) }
            .min { $0.startDate < $1.startDate }
            .map(calendarEvent)
    }

    private func calendarEvent(_ event: EKEvent) -> CalendarEvent {
        CalendarEvent(
            title: event.title ?? "Event",
            start: event.startDate,
            end: event.endDate,
            isAllDay: event.isAllDay,
            color: event.calendar.map { Color(cgColor: $0.cgColor) } ?? .red,
            link: meetingLink(in: event)
        )
    }

    private func isNext(_ event: EKEvent, at now: Date) -> Bool {
        if event.startDate > now { return true }
        return event.startDate > now.addingTimeInterval(-minutesToJoinLate * 60) && meetingLink(in: event) != nil
    }

    private func meetingLink(in event: EKEvent) -> URL? {
        MeetingLink.find(in: [event.url?.absoluteString, event.location, event.notes])
    }

    private func isDeclined(_ event: EKEvent) -> Bool {
        event.attendees?.contains { $0.isCurrentUser && $0.participantStatus == .declined } ?? false
    }
}
