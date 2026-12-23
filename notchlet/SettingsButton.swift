import SwiftUI

struct SettingsButton: View {
    let open: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: open) {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white.opacity(isHovering ? 0.95 : 0.55))
                .rotationEffect(.degrees(isHovering ? 45 : 0))
                .frame(width: 28, height: 28)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.snappy(duration: 0.25), value: isHovering)
        .help("Open settings")
        .accessibilityLabel("Settings")
    }
}
