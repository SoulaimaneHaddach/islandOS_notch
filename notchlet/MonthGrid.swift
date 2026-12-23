import SwiftUI

struct MonthGrid: View {
    let month: CalendarMonth
    let selected: Date
    let select: (Date) -> Void

    var body: some View {
        let weeks = month.weeks
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(month.weekdayLetters.enumerated()), id: \.offset) { _, letter in
                    Text(letter)
                        .frame(maxWidth: .infinity)
                }
            }
            .font(.system(size: 8, weight: .bold, design: .rounded))
            .foregroundStyle(.secondary)
            .frame(height: 11)
            ForEach(weeks.indices, id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(weeks[week].indices, id: \.self) { column in
                        if let day = weeks[week][column] {
                            DayButton(
                                day: day,
                                isSelected: day == selected,
                                hasEvents: !month.events(on: day).isEmpty,
                                select: select
                            )
                        } else {
                            Color.clear
                        }
                    }
                }
            }
        }
        .frame(width: 154)
    }
}

struct DayButton: View {
    let day: Date
    let isSelected: Bool
    let hasEvents: Bool
    let select: (Date) -> Void

    private var isToday: Bool {
        Calendar.current.isDateInToday(day)
    }

    private var fill: Color {
        if isSelected { return isToday ? .red : .white }
        return hasEvents ? .white.opacity(0.2) : .clear
    }

    private var textColor: Color {
        if isSelected { return isToday ? .white : .black }
        return isToday ? .red : .white
    }

    var body: some View {
        Button { select(day) } label: {
            Text(day, format: .dateTime.day())
                .font(.system(size: 9.5, weight: isToday || isSelected ? .bold : .medium, design: .rounded))
                .foregroundStyle(textColor)
                .frame(width: 20, height: 13)
                .background(fill, in: Capsule())
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(day, format: .dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue(hasEvents ? "Has events" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
