import SwiftUI

struct FocusPage: View {
    let week: [FocusDay]

    private var today: Int {
        week.last?.sessions ?? 0
    }

    private var total: Int {
        week.map(\.sessions).reduce(0, +)
    }

    private var most: Int {
        max(1, week.map(\.sessions).max() ?? 1)
    }

    var body: some View {
        HStack(spacing: 20) {
            HStack(spacing: 10) {
                Text("\(today)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.orange)
                    .contentTransition(.numericText())
                VStack(alignment: .leading, spacing: 1) {
                    Text(today == 1 ? "session today" : "sessions today")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    Text("\(total) in 7 days")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .fixedSize()
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                ForEach(week) { day in
                    FocusBar(day: day, share: Double(day.sessions) / Double(most), isToday: day == week.last)
                }
            }
            .frame(maxWidth: 260)
        }
        .padding(.top, 2)
        .padding(.bottom, 14)
        .animation(.snappy, value: week)
    }
}

struct FocusBar: View {
    let day: FocusDay
    let share: Double
    let isToday: Bool

    private var color: Color {
        if day.sessions == 0 { return .white.opacity(0.15) }
        return .orange.opacity(isToday ? 1 : 0.55)
    }

    var body: some View {
        VStack(spacing: 3) {
            GeometryReader { area in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(color)
                    .frame(height: max(5, area.size.height * share))
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .frame(maxWidth: 16)
            Text(day.date, format: .dateTime.weekday(.narrow))
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundStyle(isToday ? .primary : .secondary)
        }
        .frame(maxWidth: .infinity)
        .help(day.label)
        .accessibilityElement()
        .accessibilityLabel(Text(day.date, format: .dateTime.weekday(.wide)))
        .accessibilityValue(day.label)
    }
}
