import SwiftUI

struct CountdownText: View {
    let session: FocusSession

    var body: some View {
        TimelineView(.periodic(from: session.start, by: 1)) { context in
            let text = session.remainingText(at: context.date)
            Text(text)
                .monospacedDigit()
                .contentTransition(.numericText(countsDown: true))
                .animation(.snappy, value: text)
        }
    }
}
