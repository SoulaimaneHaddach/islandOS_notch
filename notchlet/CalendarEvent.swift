import SwiftUI

struct CalendarEvent: Equatable {
    let title: String
    let start: Date
    let color: Color

    func minutesUntilStart(from date: Date) -> Int {
        max(0, Int((start.timeIntervalSince(date) / 60).rounded(.up)))
    }
}
