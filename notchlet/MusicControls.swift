import SwiftUI

struct MusicControls: View {
    let isPlaying: Bool
    let send: (MusicCommand) -> Void

    var body: some View {
        HStack(spacing: 10) {
            button("backward.fill", label: "Previous song", command: .previous)
            button(isPlaying ? "pause.fill" : "play.fill", label: isPlaying ? "Pause" : "Play", command: .playPause)
            button("forward.fill", label: "Next song", command: .next)
        }
        .buttonStyle(IconButtonStyle())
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
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .frame(width: 32, height: 32)
            .background(.white.opacity(configuration.isPressed ? 0.2 : 0), in: Circle())
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
