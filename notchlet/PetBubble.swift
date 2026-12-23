import SwiftUI

struct PetBubble: View {
    let pose: PetPose

    var body: some View {
        switch pose {
        case .sleeping: SleepLetters().transition(.opacity)
        case .dancing: MusicNotes().transition(.opacity)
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
