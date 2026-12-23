import SwiftUI

struct CatStage: View {
    let model: CatModel

    private var side: Double {
        model.isFacingLeft ? -1 : 1
    }

    var body: some View {
        CatBody(pose: model.pose, look: model.mouseDirection.map { $0 * side } ?? 0.3)
            .scaleEffect(x: side)
            .overlay(alignment: .top) {
                if model.pose == .sleeping {
                    SleepLetters()
                        .offset(x: 13 * side, y: 0)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: model.pose)
            .offset(x: model.position)
            .padding(.bottom, 2)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }
}
