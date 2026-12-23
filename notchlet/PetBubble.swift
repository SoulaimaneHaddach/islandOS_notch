import SwiftUI

struct PetBubble: View {
    let pose: PetPose

    var body: some View {
        switch pose {
        case .sleeping: SleepLetters().transition(.opacity)
        case .dancing: MusicNotes().transition(.opacity)
        case .happy: Hearts().transition(.opacity)
        case .tired: LowBattery().transition(.opacity)
        default: EmptyView()
        }
    }
}

struct MusicNotes: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.6)) { context in
            let isUp = Int(context.date.timeIntervalSinceReferenceDate / 0.6).isMultiple(of: 2)
            HStack(spacing: 1) {
                Text(verbatim: "♪")
                    .offset(y: isUp ? 0 : 3)
                Text(verbatim: "♫")
                    .offset(y: isUp ? 3 : 0)
            }
            .animation(.easeOut(duration: 0.2), value: isUp)
        }
        .font(.system(size: 8, weight: .bold, design: .rounded))
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.6), radius: 1)
        .accessibilityHidden(true)
    }
}

struct Hearts: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRising = false

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: "heart.fill")
                    .font(.system(size: 5 + CGFloat(index)))
                    .offset(x: CGFloat(index) * 5 - 5, y: isRising ? 0 : 12)
                    .opacity(isRising ? 0 : 1)
                    .animation(
                        .easeOut(duration: 1).delay(Double(index) * 0.3).repeatForever(autoreverses: false),
                        value: isRising
                    )
            }
        }
        .foregroundStyle(Color(red: 1, green: 0.36, blue: 0.5))
        .shadow(color: .black.opacity(0.35), radius: 1)
        .onAppear { isRising = !reduceMotion }
        .accessibilityHidden(true)
    }
}

struct LowBattery: View {
    private let red = Color(red: 1, green: 0.3, blue: 0.27)

    var body: some View {
        HStack(spacing: 0.5) {
            RoundedRectangle(cornerRadius: 1.5)
                .strokeBorder(.white, lineWidth: 0.8)
                .frame(width: 11, height: 6)
                .overlay(alignment: .leading) {
                    red
                        .frame(width: 2.4, height: 3)
                        .padding(.leading, 1.5)
                }
            Capsule()
                .fill(.white)
                .frame(width: 1, height: 2.5)
        }
        .padding(.top, 2)
        .shadow(color: .black.opacity(0.6), radius: 1)
        .accessibilityHidden(true)
    }
}
