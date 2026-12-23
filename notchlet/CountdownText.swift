import SwiftUI

struct CountdownText: View {
    let session: FocusSession

    var body: some View {
        TimelineView(.periodic(from: session.start, by: 1)) { context in
            Text(session.remainingText(at: context.date))
                .monospacedDigit()
        }
    }
}
