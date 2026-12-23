import SwiftUI

struct EverySecond<Content: View>: View {
    @Environment(\.isOnScreen) private var isOnScreen
    let start: Date
    @ViewBuilder let content: (Date) -> Content

    var body: some View {
        if isOnScreen {
            TimelineView(.periodic(from: start, by: 1)) { context in
                content(context.date)
            }
            .transition(.identity)
        } else {
            content(.now)
                .transition(.identity)
        }
    }
}

extension EnvironmentValues {
    @Entry var isOnScreen = true
}
