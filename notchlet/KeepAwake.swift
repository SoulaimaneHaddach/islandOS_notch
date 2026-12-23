import Foundation

@MainActor
final class KeepAwake {
    private var activity: NSObjectProtocol?

    func set(_ isOn: Bool) {
        if let activity {
            ProcessInfo.processInfo.endActivity(activity)
            self.activity = nil
        }
        guard isOn else { return }
        activity = ProcessInfo.processInfo.beginActivity(
            options: [.idleSystemSleepDisabled, .idleDisplaySleepDisabled],
            reason: "Keep awake is on in notchlet"
        )
    }
}
