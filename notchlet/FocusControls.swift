import SwiftUI

struct FocusControls: View {
    let session: FocusSession?
    let sessionsToday: Int
    let start: (Int) -> Void
    let stop: () -> Void
    @AppStorage(FocusLength.short.rawValue) private var shortMinutes = FocusLength.short.defaultMinutes
    @AppStorage(FocusLength.medium.rawValue) private var mediumMinutes = FocusLength.medium.defaultMinutes
    @AppStorage(FocusLength.long.rawValue) private var longMinutes = FocusLength.long.defaultMinutes

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: session?.isBreak == true ? "leaf.fill" : "timer")
                .foregroundStyle(color)
            if let session {
                CountdownText(session: session)
                    .font(.system(.title2, design: .rounded, weight: .semibold))
                    .foregroundStyle(color)
                Spacer()
                Button(action: stop) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(RoundButtonStyle(tint: color))
                .accessibilityLabel(session.isBreak ? "Stop the break" : "Stop focus")
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Focus")
                    if sessionsToday > 0 {
                        Text("\(sessionsToday) today")
                            .font(.system(.caption2, design: .rounded, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .lineLimit(1)
                Spacer()
                Group {
                    startButton(minutes: shortMinutes)
                    startButton(minutes: mediumMinutes)
                    startButton(minutes: longMinutes)
                }
                .buttonStyle(RoundButtonStyle(tint: .white))
            }
        }
        .font(.system(.subheadline, design: .rounded, weight: .semibold))
        .frame(height: 34)
    }

    private var color: Color {
        session?.isBreak == true ? .mint : .orange
    }

    private func startButton(minutes: Int) -> some View {
        Button("\(minutes)") { start(minutes) }
            .accessibilityLabel("Focus for \(minutes) minutes")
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
