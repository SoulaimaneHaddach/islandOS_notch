import SwiftUI

struct MirrorButton: View {
    let isOpen: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            Image(systemName: isOpen ? "person.crop.square.fill" : "person.crop.square")
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(RoundButtonStyle(tint: isOpen ? .yellow : .white))
        .animation(.snappy, value: isOpen)
        .help(isOpen ? "Close the mirror" : "Open the mirror")
        .accessibilityLabel("Mirror")
        .accessibilityValue(isOpen ? "On" : "Off")
    }
}
