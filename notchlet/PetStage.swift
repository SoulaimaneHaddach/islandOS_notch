import SwiftUI

struct PetStage: View {
    let pets: [PetModel]
    let ball: BallModel

    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach(pets, id: \.friend) { pet in
                PetView(model: pet)
            }
            BallView(ball: ball)
        }
        .padding(.bottom, 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }
}

struct PetView: View {
    let model: PetModel

    private var side: Double {
        model.isFacingLeft ? -1 : 1
    }

    var body: some View {
        PetBody(kind: model.kind, pose: model.pose, look: model.mouseDirection.map { $0 * side }, color: model.color)
            .scaleEffect(x: side)
            .overlay(alignment: .top) {
                if model.pose == .sleeping {
                    SleepLetters()
                        .offset(x: 13 * side)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: model.pose)
            .offset(x: model.position, y: -model.jumpHeight)
    }
}

struct PetBody: View {
    let kind: PetKind
    let pose: PetPose
    let look: Double?
    let color: Int

    var body: some View {
        let colors = PetColors(hex: color)
        Group {
            switch kind {
            case .cat: CatBody(pose: pose, look: look ?? 0.3, colors: colors)
            case .robot: RobotBody(pose: pose, look: look ?? 0, colors: colors)
            case .nobody: EmptyView()
            }
        }
        .shadow(color: colors.outline, radius: 1)
    }
}
