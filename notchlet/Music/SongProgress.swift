import SwiftUI

struct SongProgress: View {
    let song: Song
    let color: Color
    var isSmooth = true

    var body: some View {
        EverySecond(start: song.updatedAt) { date in
            let position = song.position(at: date)
            HStack(spacing: 8) {
                Text(timeText(position))
                    .frame(width: 34, alignment: .leading)
                bar(fraction: song.duration > 0 ? position / song.duration : 0)
                    .animation(isSmooth ? .linear(duration: 1) : nil, value: position)
                    .geometryGroup()
                Text("-" + timeText(song.duration - position))
                    .frame(width: 34, alignment: .trailing)
            }
        }
        .font(.caption2.weight(.medium))
        .monospacedDigit()
        .lineLimit(1)
        .foregroundStyle(.secondary)
        .frame(height: 14)
        .accessibilityHidden(true)
    }

    private func bar(fraction: Double) -> some View {
        Capsule()
            .fill(.white.opacity(0.2))
            .overlay {
                GeometryReader { geometry in
                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * fraction)
                }
            }
            .clipShape(Capsule())
            .frame(height: 5)
    }

    private func timeText(_ seconds: TimeInterval) -> String {
        Duration.seconds(seconds.rounded(.down)).formatted(.time(pattern: .minuteSecond))
    }
}
