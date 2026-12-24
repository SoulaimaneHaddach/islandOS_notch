import SwiftUI

struct CalendarMonth: Equatable {
    let start: Date
    var events: [CalendarEvent] = []
    private let calendar = Calendar.current

    init(containing date: Date = .now) {
        start = calendar.dateInterval(of: .month, for: date)?.start ?? date
    }

    var end: Date {
        calendar.date(byAdding: .month, value: 1, to: start) ?? start
    }

    var weeks: [[Date?]] {
        let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        let empty = (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7
        var days = [Date?](repeating: nil, count: empty)
        days += (0..<count).map { calendar.date(byAdding: .day, value: $0, to: start) }
        days += [Date?](repeating: nil, count: (7 - days.count % 7) % 7)
        return stride(from: 0, to: days.count, by: 7).map { Array(days[$0..<$0 + 7]) }
    }

    var weekdayLetters: [String] {
        let letters = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(letters[first...] + letters[..<first])
    }

    func month(after months: Int) -> CalendarMonth {
        CalendarMonth(containing: calendar.date(byAdding: .month, value: months, to: start) ?? start)
    }

    func contains(_ date: Date) -> Bool {
        start <= date && date < end
    }

    func events(on day: Date) -> [CalendarEvent] {
        let nextDay = calendar.date(byAdding: .day, value: 1, to: day) ?? day
        return events
            .filter { $0.start < nextDay && ($0.end > day || $0.start >= day) }
            .sorted { ($0.isAllDay ? 0 : 1, $0.start) < ($1.isAllDay ? 0 : 1, $1.start) }
    }

    func eventColors(on day: Date) -> [Color] {
        var colors: [Color] = []
        for event in events(on: day) where !colors.contains(event.color) && colors.count < 3 {
            colors.append(event.color)
        }
        return colors
    }
}
