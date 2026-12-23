import SwiftUI

struct EventRow: View {
    let event: CalendarEvent
    let join: () -> Void

    var body: some View {
        TimelineView(.everyMinute) { context in
            HStack(spacing: 6) {
                Capsule()
                    .fill(event.color)
                    .frame(width: 3, height: 14)
                Text(event.title)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if event.canJoin(at: context.date) {
                    Button("Join", action: join)
                        .buttonStyle(JoinButtonStyle())
                } else if !event.isAllDay {
                    Text(event.start, format: .dateTime.hour().minute())
                        .foregroundStyle(.secondary)
                        .fixedSize()
                }
            }
        }
        .font(.system(.caption, design: .rounded, weight: .medium))
        .padding(.leading, 8)
        .padding(.trailing, 5)
        .frame(height: 26)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct JoinButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.caption, design: .rounded, weight: .bold))
            .foregroundStyle(.black)
            .padding(.horizontal, 8)
            .frame(height: 18)
            .background(.green.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
            .contentShape(Capsule())
            .fixedSize()
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
