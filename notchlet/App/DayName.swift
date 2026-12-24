import Foundation

extension Date {
    var dayName: String {
        formatted(Date.ISO8601FormatStyle(timeZone: Calendar.current.timeZone).year().month().day())
    }
}
