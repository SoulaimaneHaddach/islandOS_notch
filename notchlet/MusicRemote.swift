import AppKit
import ImageIO

enum MusicCommand: String {
    case playPause = "playpause"
    case next = "next track"
    case previous = "previous track"
}

@MainActor
enum MusicRemote {
    private static let coverPixels = 320
    private static let session = URLSession(configuration: .ephemeral)
    private static var scripts: [String: NSAppleScript] = [:]

    static func send(_ command: MusicCommand, to player: MusicPlayer) {
        run(command.rawValue, in: player)
    }

    static func playingSong(in player: MusicPlayer) -> Song? {
        guard let title = run("if player state is playing then return name of current track", in: player)?.stringValue else { return nil }
        let duration = run("duration of current track", in: player)?.doubleValue ?? 0
        let info: [String: Any] = [
            "Name": title,
            "Artist": run("artist of current track", in: player)?.stringValue ?? "",
            "Player State": "Playing",
            "Duration": player == .appleMusic ? duration * 1000 : duration,
            "Playback Position": position(in: player)
        ]
        return Song(info: info, player: player)
    }

    static func position(in player: MusicPlayer) -> TimeInterval {
        run("player position", in: player)?.doubleValue ?? 0
    }

    static func cover(from player: MusicPlayer) async -> NSImage? {
        switch player {
        case .spotify: return await downloadedCover(from: player)
        case .appleMusic:
            if let cover = storedCover(in: player) { return cover }
            try? await Task.sleep(for: .seconds(1))
            return Task.isCancelled ? nil : storedCover(in: player)
        }
    }

    private static func storedCover(in player: MusicPlayer) -> NSImage? {
        guard let data = run("raw data of artwork 1 of current track", in: player)?.data else { return nil }
        return smallCover(from: data)
    }

    private static func downloadedCover(from player: MusicPlayer) async -> NSImage? {
        guard let link = run("artwork url of current track", in: player)?.stringValue,
              let url = URL(string: link),
              player.canLoadCover(from: url),
              let (data, _) = try? await session.data(from: url) else { return nil }
        return smallCover(from: data)
    }

    private static func smallCover(from data: Data) -> NSImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: coverPixels
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return NSImage(cgImage: image, size: .zero)
    }

    @discardableResult
    private static func run(_ command: String, in player: MusicPlayer) -> NSAppleEventDescriptor? {
        let isRunning = !NSRunningApplication.runningApplications(withBundleIdentifier: player.bundleID).isEmpty
        guard isRunning else { return nil }
        let source = """
        with timeout of 5 seconds
            tell application id "\(player.bundleID)" to \(command)
        end timeout
        """
        let script = scripts[source] ?? NSAppleScript(source: source)
        scripts[source] = script
        var error: NSDictionary?
        let result = script?.executeAndReturnError(&error)
        if let error {
            print("Music control failed:", error)
            return nil
        }
        return result
    }
}
