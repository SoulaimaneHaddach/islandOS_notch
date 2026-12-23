import SwiftUI

struct SleepLetters: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 2)) { context in
            let count = Int(context.date.timeIntervalSinceReferenceDate / 2) % 3 + 1
            HStack(alignment: .bottom, spacing: 1) {
                ForEach(0..<3, id: \.self) { index in
                    Text("z")
                        .font(.system(size: 6 + CGFloat(index) * 1.5, weight: .bold, design: .rounded))
                        .offset(y: CGFloat(index) * -2)
                        .opacity(index < count ? 1 : 0)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: count)
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.6), radius: 1)
        .accessibilityHidden(true)
    }
}
