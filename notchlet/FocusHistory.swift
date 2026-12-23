import Foundation

struct FocusDay: Identifiable, Equatable {
    let date: Date
    let sessions: Int

    var id: Date {
        date
    }

    var label: String {
        sessions == 1 ? "1 session" : "\(sessions) sessions"
    }
}

enum FocusHistory {
    private static let key = "focusSessions"

    static func addSession(at date: Date = .now) {
        var days = saved
        days[name(of: date), default: 0] += 1
        UserDefaults.standard.set(days, forKey: key)
    }

    static func lastWeek(until today: Date = .now) -> [FocusDay] {
        let days = saved
        let today = Calendar.current.startOfDay(for: today)
        return (0..<7).reversed().compactMap { daysAgo in
            guard let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: today) else { return nil }
            return FocusDay(date: date, sessions: days[name(of: date)] ?? 0)
        }
    }

    private static var saved: [String: Int] {
        UserDefaults.standard.dictionary(forKey: key) as? [String: Int] ?? [:]
    }

    private static func name(of date: Date) -> String {
        date.formatted(Date.ISO8601FormatStyle(timeZone: Calendar.current.timeZone).year().month().day())
    }
}
