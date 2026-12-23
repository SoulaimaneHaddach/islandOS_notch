import Foundation

struct Song: Equatable {
    let title: String
    let artist: String
    let isPlaying: Bool
    let player: MusicPlayer
    let duration: TimeInterval
    var startPosition: TimeInterval?
    let updatedAt: Date

    init?(info: [AnyHashable: Any]?, player: MusicPlayer) {
        guard let title = info?["Name"] as? String, !title.isEmpty,
              let state = info?["Player State"] as? String, state != "Stopped" else { return nil }
        self.title = title
        self.artist = info?["Artist"] as? String ?? ""
        self.isPlaying = state == "Playing"
        self.player = player
        self.duration = (info?["Duration"] as? Double ?? info?["Total Time"] as? Double ?? 0) / 1000
        self.startPosition = info?["Playback Position"] as? Double
        self.updatedAt = .now
    }

    func position(at date: Date) -> TimeInterval {
        let playedSince = isPlaying ? max(0, date.timeIntervalSince(updatedAt)) : 0
        return min((startPosition ?? 0) + playedSince, duration)
    }

    func isSameTrack(as other: Song?) -> Bool {
        title == other?.title && artist == other?.artist
    }
}

enum MusicPlayer: CaseIterable {
    case spotify
    case appleMusic

    var bundleID: String {
        switch self {
        case .spotify: "com.spotify.client"
        case .appleMusic: "com.apple.Music"
        }
    }

    func canLoadCover(from url: URL) -> Bool {
        guard self == .spotify, url.scheme == "https", let host = url.host() else { return false }
        return host.hasSuffix(".scdn.co") || host.hasSuffix(".spotifycdn.com")
    }

    var changeNotification: Notification.Name {
        switch self {
        case .spotify: Notification.Name("com.spotify.client.PlaybackStateChanged")
        case .appleMusic: Notification.Name("com.apple.Music.playerInfo")
        }
    }
}
