import SwiftUI

struct CalendarEvent: Equatable {
    let title: String
    let start: Date
    let end: Date
    let isAllDay: Bool
    let color: Color
    let link: URL?

    func minutesUntilStart(from date: Date) -> Int {
        max(0, Int((start.timeIntervalSince(date) / 60).rounded(.up)))
    }

    func isSoon(at date: Date) -> Bool {
        minutesUntilStart(from: date) <= 10
    }

    func canJoin(at date: Date) -> Bool {
        link != nil && !isAllDay && isSoon(at: date) && date < end
    }

    func isNow(at date: Date) -> Bool {
        !isAllDay && start <= date && date < end
    }

    func isOver(at date: Date) -> Bool {
        !isAllDay && end <= date
    }

    func isSame(as other: CalendarEvent?) -> Bool {
        title == other?.title && start == other?.start
    }
}
