import EventKit

@MainActor
final class CalendarMonitor {
    private let store = EKEventStore()

    func start() {
        Task {
            let isAllowed = (try? await store.requestFullAccessToEvents()) ?? false
            print("Calendar access:", isAllowed)
        }
    }
}
