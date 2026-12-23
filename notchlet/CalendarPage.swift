import SwiftUI

struct CalendarPage: View {
    let month: CalendarMonth
    let selectedDay: Date
    let problem: String?
    let select: (Date) -> Void
    let moveMonth: (Int) -> Void
    let showToday: () -> Void
    let join: (CalendarEvent) -> Void

    private var dayName: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(selectedDay) { return "Today" }
        if calendar.isDateInTomorrow(selectedDay) { return "Tomorrow" }
        if calendar.isDateInYesterday(selectedDay) { return "Yesterday" }
        return selectedDay.formatted(.dateTime.weekday(.wide))
    }

    var body: some View {
        HStack(spacing: 20) {
            VStack(spacing: 0) {
                monthTitle
                ZStack {
                    MonthGrid(month: month, selected: selectedDay, select: select)
                        .id(month.start)
                        .transition(.blurReplace)
                }
            }
            .frame(width: 182)
            VStack(alignment: .leading, spacing: 7) {
                dayTitle
                ZStack(alignment: .top) {
                    events
                        .id(selectedDay)
                        .transition(.blurReplace)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .padding(.top, 2)
        .padding(.bottom, 12)
        .animation(.snappy(duration: 0.3), value: selectedDay)
        .animation(.snappy(duration: 0.3), value: month)
    }

    private var monthTitle: some View {
        HStack(spacing: 0) {
            Button(action: showToday) {
                HStack(spacing: 5) {
                    Text(month.start, format: .dateTime.month(.wide))
                    Text(month.start, format: .dateTime.year())
                        .foregroundStyle(.secondary)
                }
                .contentShape(Rectangle())
            }
            .help("Go to today")
            Spacer(minLength: 0)
            monthButton("chevron.left", label: "Previous month", months: -1)
            monthButton("chevron.right", label: "Next month", months: 1)
        }
        .buttonStyle(.plain)
        .font(.system(size: 13, weight: .bold, design: .rounded))
        .lineLimit(1)
        .padding(.leading, 6)
        .frame(height: 20)
    }

    private var dayTitle: some View {
        HStack(spacing: 5) {
            Text(dayName)
            Text(selectedDay, format: .dateTime.day().month(.abbreviated))
                .foregroundStyle(.secondary)
        }
        .font(.system(size: 13, weight: .bold, design: .rounded))
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(height: 20)
    }

    @ViewBuilder
    private var events: some View {
        let events = month.events(on: selectedDay)
        if problem != nil || events.isEmpty {
            VStack(spacing: 6) {
                Image(systemName: problem == nil ? "checkmark.circle" : "hand.raised.fill")
                    .font(.system(size: 20, weight: .medium))
                Text(problem ?? "Nothing planned")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(spacing: 5) {
                    ForEach(Array(events.enumerated()), id: \.offset) { _, event in
                        EventCard(event: event) { join(event) }
                    }
                }
            }
            .scrollIndicators(.never)
        }
    }

    private func monthButton(_ icon: String, label: String, months: Int) -> some View {
        Button { moveMonth(months) } label: {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 20)
                .contentShape(Rectangle())
        }
        .help(label)
        .accessibilityLabel(label)
    }
}
