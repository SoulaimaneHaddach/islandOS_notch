import SwiftUI

struct CornerButton: View {
    let icon: String
    let label: String
    var isOn = false
    var turns = false
    let action: () -> Void
    @State private var isHovering = false

    private var color: Color {
        if isOn { return .yellow }
        return .white.opacity(isHovering ? 0.95 : 0.55)
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .contentTransition(.symbolEffect(.replace))
                .foregroundStyle(color)
                .rotationEffect(.degrees(turns && isHovering ? 45 : 0))
                .frame(width: 28, height: 28)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.snappy(duration: 0.25), value: isHovering)
        .animation(.snappy, value: isOn)
        .help(label)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
