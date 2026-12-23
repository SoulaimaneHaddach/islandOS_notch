import Foundation

struct FocusSession {
    let start: Date
    let end: Date

    func remainingText(at date: Date) -> String {
        let seconds = max(0, Int(end.timeIntervalSince(date).rounded()))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
