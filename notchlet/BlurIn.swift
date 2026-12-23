import SwiftUI

struct BlurIn: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isVisible: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(isVisible || reduceMotion ? 1 : 0.9, anchor: .top)
            .blur(radius: isVisible || reduceMotion ? 0 : 12)
            .opacity(isVisible ? 1 : 0)
            .environment(\.isOnScreen, isVisible)
    }
}
