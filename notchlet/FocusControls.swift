import SwiftUI

struct FocusControls: View {
    let session: FocusSession?
    let start: (Int) -> Void
    let stop: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer")
            if let session {
                CountdownText(session: session)
                Spacer()
                Button("Stop", action: stop)
            } else {
                Text("Focus")
                Spacer()
                ForEach([15, 25, 50], id: \.self) { minutes in
                    Button("\(minutes) min") { start(minutes) }
                }
            }
        }
        .buttonStyle(IslandButtonStyle())
    }
}

struct IslandButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.white.opacity(configuration.isPressed ? 0.35 : 0.18), in: Capsule())
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
