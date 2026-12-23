import AppKit

enum MusicCommand: String {
    case playPause = "playpause"
    case next = "next track"
    case previous = "previous track"
}

@MainActor
enum MusicRemote {
    private static let session = URLSession(configuration: .ephemeral)

    static func send(_ command: MusicCommand, to player: MusicPlayer) {
        run(command.rawValue, in: player)
    }

    static func playingSong(in player: MusicPlayer) -> Song? {
        guard let title = run("if player state is playing then return name of current track", in: player) else { return nil }
        let artist = run("artist of current track", in: player) ?? ""
        return Song(info: ["Name": title, "Artist": artist, "Player State": "Playing"], player: player)
    }

    static func cover(from player: MusicPlayer) async -> NSImage? {
        guard let link = run("artwork url of current track", in: player),
              let url = URL(string: link),
              player.canLoadCover(from: url),
              let (data, _) = try? await session.data(from: url) else { return nil }
        return NSImage(data: data)
    }

    @discardableResult
    private static func run(_ command: String, in player: MusicPlayer) -> String? {
        let isRunning = !NSRunningApplication.runningApplications(withBundleIdentifier: player.bundleID).isEmpty
        guard isRunning else { return nil }
        let script = NSAppleScript(source: "tell application id \"\(player.bundleID)\" to \(command)")
        var error: NSDictionary?
        let result = script?.executeAndReturnError(&error)
        if let error {
            print("Music control failed:", error)
            return nil
        }
        return result?.stringValue
    }
}
