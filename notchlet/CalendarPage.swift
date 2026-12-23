import SwiftUI

struct CalendarPage: View {
    let month: CalendarMonth
    let selectedDay: Date
    let problem: String?
    let select: (Date) -> Void
    let moveMonth: (Int) -> Void
    let join: (CalendarEvent) -> Void

    var body: some View {
        HStack(spacing: 14) {
            MonthGrid(month: month, selected: selectedDay, select: select)
            VStack(spacing: 4) {
                HStack(spacing: 0) {
                    Text(selectedDay, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    monthButton("chevron.left", label: "Previous month", months: -1)
                    monthButton("chevron.right", label: "Next month", months: 1)
                }
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .frame(height: 18)
                events
            }
        }
        .padding(.top, 2)
        .padding(.bottom, 12)
        .animation(.snappy(duration: 0.25), value: selectedDay)
        .animation(.snappy(duration: 0.25), value: month)
    }

    @ViewBuilder
    private var events: some View {
        let events = month.events(on: selectedDay)
        if problem != nil || events.isEmpty {
            Text(problem ?? "Nothing planned")
                .font(.system(.caption, design: .rounded, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(Array(events.enumerated()), id: \.offset) { _, event in
                        EventRow(event: event) { join(event) }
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
                .frame(width: 20, height: 18)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}
