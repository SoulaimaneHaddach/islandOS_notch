import SwiftUI

struct AwakeButton: View {
    let isAwake: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            Image(systemName: isAwake ? "cup.and.saucer.fill" : "cup.and.saucer")
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(RoundButtonStyle(tint: isAwake ? .yellow : .white))
        .animation(.snappy, value: isAwake)
        .help(isAwake ? "Let the Mac sleep" : "Keep the Mac awake")
        .accessibilityLabel("Keep awake")
        .accessibilityValue(isAwake ? "On" : "Off")
    }
}
