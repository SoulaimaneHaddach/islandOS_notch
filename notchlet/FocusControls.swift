import SwiftUI

struct FocusControls: View {
    let session: FocusSession?
    let start: (Int) -> Void
    let stop: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer")
                .foregroundStyle(.orange)
            if let session {
                CountdownText(session: session)
                    .font(.system(.title2, design: .rounded, weight: .semibold))
                    .foregroundStyle(.orange)
                Spacer()
                Button(action: stop) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(RoundButtonStyle(tint: .orange))
                .accessibilityLabel("Stop focus")
            } else {
                Text("Focus")
                Spacer()
                ForEach([15, 25, 50], id: \.self) { minutes in
                    Button("\(minutes)") { start(minutes) }
                        .accessibilityLabel("Focus for \(minutes) minutes")
                }
                .buttonStyle(RoundButtonStyle(tint: .white))
            }
        }
        .font(.system(.subheadline, design: .rounded, weight: .semibold))
        .frame(height: 34)
    }
}

struct RoundButtonStyle: ButtonStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: 34, height: 34)
            .background(tint.opacity(configuration.isPressed ? 0.35 : 0.18), in: Circle())
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
