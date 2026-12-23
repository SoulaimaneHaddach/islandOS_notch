import SwiftUI

struct BatteryView: View {
    let battery: BatteryStatus

    private var color: Color {
        if battery.isPluggedIn { return .green }
        return battery.percent <= 20 ? .red : .white
    }

    var body: some View {
        HStack(spacing: 6) {
            Text("\(battery.percent)%")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .monospacedDigit()
            if battery.isPluggedIn {
                Image(systemName: "bolt.fill")
                    .font(.caption)
            }
            icon
        }
        .foregroundStyle(color)
        .animation(.smooth, value: battery)
    }

    private var icon: some View {
        HStack(spacing: 1.5) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(.white.opacity(0.4), lineWidth: 1)
                .frame(width: 26, height: 13)
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(color)
                        .frame(width: 22 * CGFloat(battery.percent) / 100, height: 9)
                        .padding(.leading, 2)
                }
            Capsule()
                .fill(.white.opacity(0.4))
                .frame(width: 2, height: 5)
        }
    }
}
