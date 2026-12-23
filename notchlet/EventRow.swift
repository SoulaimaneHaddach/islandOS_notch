import SwiftUI

struct EventRow: View {
    let event: CalendarEvent?

    var body: some View {
        HStack(spacing: 8) {
            if let event {
                Capsule()
                    .fill(event.color)
                    .frame(width: 4, height: 18)
                Text(event.title)
                    .lineLimit(1)
                Spacer()
                Text(event.start, format: .dateTime.hour().minute())
                    .foregroundStyle(.secondary)
                    .fixedSize()
            } else {
                Image(systemName: "calendar")
                Text("No upcoming events")
                Spacer()
            }
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(event == nil ? .secondary : .primary)
        .padding(.horizontal, 12)
        .frame(height: 36)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
