import SwiftUI

struct EventRow: View {
    let event: CalendarEvent
    let join: () -> Void

    var body: some View {
        TimelineView(.everyMinute) { context in
            HStack(spacing: 8) {
                Capsule()
                    .fill(event.color)
                    .frame(width: 4, height: 18)
                Text(event.title)
                    .lineLimit(1)
                Spacer()
                Text(event.start, format: .dateTime.hour().minute())
                    .foregroundStyle(.secondary)
                    .fixedSize()
                if event.link != nil, event.isSoon(at: context.date) {
                    Button("Join", action: join)
                        .buttonStyle(JoinButtonStyle())
                }
            }
        }
        .font(.subheadline.weight(.medium))
        .padding(.leading, 12)
        .padding(.trailing, event.link == nil ? 12 : 7)
        .frame(height: 36)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct JoinButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.caption, design: .rounded, weight: .bold))
            .foregroundStyle(.black)
            .padding(.horizontal, 11)
            .frame(height: 24)
            .background(.green.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
            .contentShape(Capsule())
            .fixedSize()
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
