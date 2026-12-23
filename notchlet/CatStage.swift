import SwiftUI

struct CatStage: View {
    let model: CatModel

    var body: some View {
        CatBody(isWalking: model.isWalking)
            .scaleEffect(x: model.isFacingLeft ? -1 : 1)
            .offset(x: model.position)
            .padding(.bottom, 2)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
    }
}
