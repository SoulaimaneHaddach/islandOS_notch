import SwiftUI

struct MonthGrid: View {
    let month: CalendarMonth
    let selected: Date
    let select: (Date) -> Void
    @Namespace private var circle

    var body: some View {
        let weeks = month.weeks
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(month.weekdayLetters.enumerated()), id: \.offset) { _, letter in
                    Text(letter)
                        .frame(maxWidth: .infinity)
                }
            }
            .font(.system(size: 8.5, weight: .bold, design: .rounded))
            .foregroundStyle(.white.opacity(0.4))
            .frame(height: 15)
            ForEach(weeks.indices, id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(weeks[week].indices, id: \.self) { column in
                        if let day = weeks[week][column] {
                            DayButton(
                                day: day,
                                isSelected: day == selected,
                                eventColors: month.eventColors(on: day),
                                circle: circle,
                                select: select
                            )
                        } else {
                            Color.clear
                        }
                    }
                }
            }
        }
    }
}

struct DayButton: View {
    let day: Date
    let isSelected: Bool
    let eventColors: [Color]
    let circle: Namespace.ID
    let select: (Date) -> Void
    @State private var isHovering = false

    private var isToday: Bool {
        Calendar.current.isDateInToday(day)
    }

    private var textColor: Color {
        if isSelected { return isToday ? .white : .black }
        if isToday { return .red }
        return .white.opacity(Calendar.current.isDateInWeekend(day) ? 0.55 : 1)
    }

    var body: some View {
        Button { select(day) } label: {
            VStack(spacing: 0) {
                Text(day, format: .dateTime.day())
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(textColor)
                    .frame(width: 18, height: 18)
                    .background { background }
                HStack(spacing: 2) {
                    ForEach(eventColors.indices, id: \.self) { index in
                        Circle()
                            .fill(eventColors[index])
                            .frame(width: 3, height: 3)
                    }
                }
                .frame(height: 4, alignment: .bottom)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.snappy(duration: 0.2), value: isHovering)
        .accessibilityLabel(Text(day, format: .dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue(eventColors.isEmpty ? "" : "Has events")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var background: some View {
        if isSelected {
            Circle()
                .fill(isToday ? Color.red : Color.white)
                .matchedGeometryEffect(id: "selected", in: circle)
        } else if isHovering {
            Circle()
                .fill(Color.white.opacity(0.18))
        }
    }
}
