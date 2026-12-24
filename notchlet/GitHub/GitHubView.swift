import SwiftUI

struct GitHubView: View {
    let state: GitHubState
    let isNextToSong: Bool

    var body: some View {
        Group {
            switch state {
            case .ready(let year) where isNextToSong:
                VStack(alignment: .trailing, spacing: 5) {
                    GitHubSquares(weeks: year.weeks)
                    Text("\(streakText(year)) · \(year.activeDays) active days")
                        .font(.system(.caption2, design: .rounded, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 4)
                .padding(.bottom, 12)
            case .ready(let year):
                HStack(spacing: 20) {
                    BigNumber(
                        number: year.streak,
                        color: GitHubSquares.colors[4],
                        title: year.streak == 1 ? "day in a row" : "days in a row",
                        subtitle: "\(year.activeDays) active days"
                    )
                    GitHubSquares(weeks: year.weeks)
                }
                .padding(.top, 2)
                .padding(.bottom, 14)
            case .missing:
                message("No GitHub user with this name")
            case .offline:
                message("Can't get your squares from GitHub now")
            case .loading, .off:
                message("Getting your squares...")
            }
        }
        .transition(.opacity)
        .animation(.smooth, value: state)
    }

    private func streakText(_ year: GitHubYear) -> String {
        year.streak == 1 ? "1 day in a row" : "\(year.streak) days in a row"
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .font(.system(.subheadline, design: .rounded, weight: .semibold))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
    }
}

struct GitHubSquares: View {
    static let colors = [Color.white.opacity(0.12), Color(hex: 0x0E4429), Color(hex: 0x006D32), Color(hex: 0x26A641), Color(hex: 0x39D353)]
    let weeks: [[Int]]

    var body: some View {
        Canvas { context, size in
            guard size.width > 0, size.height > 0 else { return }
            let step = size.height / 6.8
            let side = step * 0.8
            let shown = weeks.suffix(Int((size.width + step - side) / step))
            let left = size.width - Double(shown.count) * step + step - side
            for (column, week) in shown.enumerated() {
                for (row, level) in week.enumerated() {
                    let square = CGRect(x: left + Double(column) * step, y: Double(row) * step, width: side, height: side)
                    context.fill(Path(roundedRect: square, cornerRadius: side * 0.25), with: .color(Self.colors[level]))
                }
            }
        }
        .accessibilityLabel("GitHub squares")
    }
}
