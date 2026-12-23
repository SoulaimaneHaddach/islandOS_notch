import AppKit

enum MusicCommand: String {
    case playPause = "playpause"
    case next = "next track"
    case previous = "previous track"
}

@MainActor
enum MusicRemote {
    static func send(_ command: MusicCommand, to player: MusicPlayer) {
        let isRunning = !NSRunningApplication.runningApplications(withBundleIdentifier: player.bundleID).isEmpty
        guard isRunning else { return }
        let script = NSAppleScript(source: "tell application id \"\(player.bundleID)\" to \(command.rawValue)")
        var error: NSDictionary?
        script?.executeAndReturnError(&error)
        if let error {
            print("Music control failed:", error)
        }
    }
}
