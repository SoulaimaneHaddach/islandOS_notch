import SwiftUI

struct PetStage: View {
    let pets: [PetModel]
    let ball: BallModel

    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach(pets.filter(\.isVisible), id: \.kind) { pet in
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
        petBody
            .scaleEffect(x: side)
            .overlay(alignment: .top) {
                if model.pose == .sleeping {
                    SleepLetters()
                        .offset(x: 13 * side)
                        .transition(.opacity)
                }
            }
            .shadow(color: .black.opacity(0.35), radius: 1)
            .animation(.easeInOut(duration: 0.25), value: model.pose)
            .offset(x: model.position, y: -model.jumpHeight)
    }

    @ViewBuilder
    private var petBody: some View {
        let look = model.mouseDirection.map { $0 * side }
        switch model.kind {
        case .orangeCat: CatBody(pose: model.pose, look: look ?? 0.3, colors: .orange)
        case .whiteCat: CatBody(pose: model.pose, look: look ?? 0.3, colors: .white)
        case .robot: RobotBody(pose: model.pose, look: look ?? 0)
        }
    }
}
