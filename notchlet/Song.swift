import Foundation

struct Song: Equatable {
    let title: String
    let artist: String
    let isPlaying: Bool
    let player: MusicPlayer

    init?(info: [AnyHashable: Any]?, player: MusicPlayer) {
        guard let title = info?["Name"] as? String, !title.isEmpty,
              let state = info?["Player State"] as? String, state != "Stopped" else { return nil }
        self.title = title
        self.artist = info?["Artist"] as? String ?? ""
        self.isPlaying = state == "Playing"
        self.player = player
    }

    func isSameTrack(as other: Song?) -> Bool {
        title == other?.title && artist == other?.artist
    }
}

enum MusicPlayer: CaseIterable {
    case spotify

    var bundleID: String {
        switch self {
        case .spotify: "com.spotify.client"
        }
    }

    func canLoadCover(from url: URL) -> Bool {
        guard url.scheme == "https", let host = url.host() else { return false }
        switch self {
        case .spotify: return host.hasSuffix(".scdn.co") || host.hasSuffix(".spotifycdn.com")
        }
    }

    var changeNotification: Notification.Name {
        switch self {
        case .spotify: Notification.Name("com.spotify.client.PlaybackStateChanged")
        }
    }
}
