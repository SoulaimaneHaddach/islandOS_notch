import EventKit
import SwiftUI

@MainActor
final class CalendarMonitor {
    private let store = EKEventStore()
    private let onChange: (CalendarEvent?) -> Void
    private var tasks: [Task<Void, Never>] = []

    init(onChange: @escaping (CalendarEvent?) -> Void) {
        self.onChange = onChange
    }

    func start() {
        Task {
            let isAllowed = (try? await store.requestFullAccessToEvents()) ?? false
            guard isAllowed else { return }
            watchCalendar()
        }
    }

    private func watchCalendar() {
        let everyMinute = Task { [weak self] in
            while !Task.isCancelled {
                self?.update()
                let secondsIntoMinute = Date.now.timeIntervalSince1970.truncatingRemainder(dividingBy: 60)
                try? await Task.sleep(for: .seconds(60 - secondsIntoMinute))
            }
        }
        let onCalendarEdit = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .EKEventStoreChanged) {
                self?.update()
            }
        }
        tasks = [everyMinute, onCalendarEdit]
    }

    private func update() {
        onChange(nextEvent(after: .now))
    }

    private func nextEvent(after now: Date) -> CalendarEvent? {
        let nextDay = now.addingTimeInterval(24 * 60 * 60)
        let predicate = store.predicateForEvents(withStart: now, end: nextDay, calendars: nil)
        let next = store.events(matching: predicate)
            .filter { !$0.isAllDay && $0.status != .canceled && !isDeclined($0) && $0.startDate > now }
            .min { $0.startDate < $1.startDate }
        guard let next else { return nil }
        return CalendarEvent(
            title: next.title ?? "Event",
            start: next.startDate,
            color: next.calendar.map { Color(cgColor: $0.cgColor) } ?? .red
        )
    }

    private func isDeclined(_ event: EKEvent) -> Bool {
        event.attendees?.contains { $0.isCurrentUser && $0.participantStatus == .declined } ?? false
    }
}
