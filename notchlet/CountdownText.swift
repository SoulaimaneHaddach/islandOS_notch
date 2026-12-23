import SwiftUI

struct CountdownText: View {
    let session: FocusSession
    var isRolling = true

    var body: some View {
        EverySecond(start: session.start) { date in
            let text = session.remainingText(at: date)
            Text(text)
                .monospacedDigit()
                .contentTransition(isRolling ? .numericText(countsDown: true) : .identity)
                .animation(isRolling ? .snappy : nil, value: text)
        }
    }
}
