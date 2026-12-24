import SwiftUI

struct PlayerIcon: View {
    let player: MusicPlayer
    let size: CGFloat

    private var icon: NSImage? {
        guard let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: player.bundleID) else { return nil }
        return NSWorkspace.shared.icon(forFile: app.path)
    }

    var body: some View {
        if let icon {
            Image(nsImage: icon)
                .resizable()
                .interpolation(.high)
                .frame(width: size, height: size)
        } else {
            Image(systemName: "music.note")
                .font(.system(size: size * 0.6, weight: .semibold))
                .foregroundStyle(.pink)
                .frame(width: size, height: size)
        }
    }
}
