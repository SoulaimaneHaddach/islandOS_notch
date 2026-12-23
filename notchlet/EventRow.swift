import SwiftUI

struct EventRow: View {
    let event: CalendarEvent

    var body: some View {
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
        }
        .font(.subheadline.weight(.medium))
        .padding(.horizontal, 12)
        .frame(height: 36)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
