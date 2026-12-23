import SwiftUI

struct EventCard: View {
    let event: CalendarEvent
    let join: () -> Void

    var body: some View {
        TimelineView(.everyMinute) { context in
            HStack(spacing: 8) {
                Capsule()
                    .fill(event.color)
                    .frame(width: 3, height: 26)
                VStack(alignment: .leading, spacing: 0) {
                    Text(event.title)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                    time
                        .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .lineLimit(1)
                Spacer(minLength: 0)
                if event.canJoin(at: context.date) {
                    Button("Join", action: join)
                        .buttonStyle(JoinButtonStyle())
                } else if event.isNow(at: context.date) {
                    Text("Now")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(event.color)
                }
            }
            .padding(.leading, 6)
            .padding(.trailing, 8)
            .frame(height: 36)
            .background(event.color.opacity(0.22), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .opacity(event.isOver(at: context.date) ? 0.45 : 1)
        }
    }

    @ViewBuilder
    private var time: some View {
        if event.isAllDay {
            Text("All day")
        } else {
            Text(event.start..<max(event.start, event.end), format: .interval.hour().minute())
        }
    }
}

struct SoonMeeting: View {
    let event: CalendarEvent
    let join: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TimelineView(.everyMinute) { context in
                let minutes = event.minutesUntilStart(from: context.date)
                Text(minutes == 0 ? "Starting now" : "Starts in \(minutes) min")
                    .font(.system(.headline, design: .rounded))
            }
            EventCard(event: event, join: join)
        }
    }
}

struct JoinButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 10, weight: .heavy, design: .rounded))
            .foregroundStyle(.black)
            .padding(.horizontal, 10)
            .frame(height: 20)
            .background(.green.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
            .contentShape(Capsule())
            .fixedSize()
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
