import SwiftUI

struct MusicControls: View {
    let isPlaying: Bool
    var iconSize = 15.0
    var spacing = 10.0
    let send: (MusicCommand) -> Void

    var body: some View {
        HStack(spacing: spacing) {
            button("backward.fill", label: "Previous song", command: .previous)
            button(isPlaying ? "pause.fill" : "play.fill", label: isPlaying ? "Pause" : "Play", command: .playPause)
            button("forward.fill", label: "Next song", command: .next)
        }
        .buttonStyle(IconButtonStyle(iconSize: iconSize))
    }

    private func button(_ icon: String, label: String, command: MusicCommand) -> some View {
        Button { send(command) } label: {
            Image(systemName: icon)
                .contentTransition(.symbolEffect(.replace))
        }
        .accessibilityLabel(label)
    }
}

struct IconButtonStyle: ButtonStyle {
    var iconSize = 15.0

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: iconSize, weight: .semibold))
            .frame(width: iconSize + 17, height: iconSize + 17)
            .background(.white.opacity(configuration.isPressed ? 0.2 : 0), in: Circle())
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
