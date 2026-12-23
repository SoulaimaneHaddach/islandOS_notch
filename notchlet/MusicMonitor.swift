import Foundation

@MainActor
final class MusicMonitor: NSObject {
    private let onChange: (MusicPlayer, Song?) -> Void

    init(onChange: @escaping (MusicPlayer, Song?) -> Void) {
        self.onChange = onChange
        super.init()
    }

    func start() {
        for player in MusicPlayer.allCases {
            DistributedNotificationCenter.default().addObserver(
                self,
                selector: #selector(playerChanged(_:)),
                name: player.changeNotification,
                object: nil,
                suspensionBehavior: .deliverImmediately
            )
        }
    }

    @objc private func playerChanged(_ notification: Notification) {
        guard let player = MusicPlayer.allCases.first(where: { $0.changeNotification == notification.name }) else { return }
        onChange(player, Song(info: notification.userInfo, player: player))
    }
}
