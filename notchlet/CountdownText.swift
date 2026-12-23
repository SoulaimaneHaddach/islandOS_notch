import SwiftUI

struct CountdownText: View {
    let session: FocusSession

    var body: some View {
        EverySecond(start: session.start) { date in
            let text = session.remainingText(at: date)
            Text(text)
                .monospacedDigit()
                .contentTransition(.numericText(countsDown: true))
                .animation(.snappy, value: text)
        }
    }
}
