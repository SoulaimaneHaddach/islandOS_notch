import SwiftUI

struct CatWords: View {
    let isAwake: Bool

    var body: some View {
        ZStack(alignment: .trailing) {
            if isAwake {
                Text("hi")
                    .transition(.opacity)
            } else {
                TimelineView(.periodic(from: .now, by: 2)) { context in
                    let count = Int(context.date.timeIntervalSinceReferenceDate / 2) % 3 + 1
                    Text(String(repeating: "z", count: count))
                        .contentTransition(.opacity)
                        .animation(.easeInOut(duration: 0.4), value: count)
                }
                .transition(.opacity)
            }
        }
        .font(.system(size: 11, weight: .semibold, design: .rounded))
        .foregroundStyle(.white.opacity(0.6))
        .animation(.easeInOut(duration: 0.2), value: isAwake)
        .accessibilityHidden(true)
    }
}
