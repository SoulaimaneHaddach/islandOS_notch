import Observation
import SwiftUI

@MainActor
@Observable
final class BallModel {
    var isVisible = false
    var position = 0.0
    var height = 0.0
    var turn = 0.0

    func appear(at start: Double) {
        position = start
        height = 0
        withAnimation(.snappy) {
            isVisible = true
        }
    }

    func disappear() {
        withAnimation(.smooth) {
            isVisible = false
        }
    }

    func fly(to target: Double) async {
        let seconds = 0.6
        withAnimation(.linear(duration: seconds)) {
            turn += target > position ? 270 : -270
            position = target
        }
        withAnimation(.easeOut(duration: seconds / 2)) {
            height = 13
        }
        try? await Task.sleep(for: .seconds(seconds / 2))
        withAnimation(.easeIn(duration: seconds / 2)) {
            height = 0
        }
        try? await Task.sleep(for: .seconds(seconds / 2))
    }
}

struct BallView: View {
    let ball: BallModel

    var body: some View {
        Circle()
            .fill(Color(red: 0.93, green: 0.27, blue: 0.33))
            .overlay {
                Rectangle()
                    .fill(.white)
                    .frame(height: 2)
            }
            .clipShape(Circle())
            .frame(width: 8, height: 8)
            .rotationEffect(.degrees(ball.turn))
            .scaleEffect(ball.isVisible ? 1 : 0.2)
            .opacity(ball.isVisible ? 1 : 0)
            .offset(x: ball.position, y: -ball.height)
            .accessibilityHidden(true)
    }
}
