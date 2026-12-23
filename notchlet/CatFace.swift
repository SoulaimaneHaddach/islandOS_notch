import SwiftUI

struct CatFace: View {
    let look: Double?
    let colors: PetColors

    private let earPink = Color(red: 1, green: 0.62, blue: 0.69)
    private let nosePink = Color(red: 1, green: 0.44, blue: 0.54)

    var body: some View {
        Canvas { context, _ in
            context.fill(triangle((2.6, 11), (3.6, 1), (10.5, 6)), with: .color(colors.main))
            context.fill(triangle((21.4, 11), (20.4, 1), (13.5, 6)), with: .color(colors.main))
            context.fill(oval(x: 12, y: 12, width: 20, height: 15), with: .color(colors.main))
            context.fill(triangle((4.6, 7), (5, 3.6), (7.8, 5.7)), with: .color(earPink))
            context.fill(triangle((19.4, 7), (19, 3.6), (16.2, 5.7)), with: .color(earPink))
            context.fill(triangle((11, 14.5), (13, 14.5), (12, 15.8)), with: .color(nosePink))
            for eye in [7.75, 16.25] {
                if let look {
                    context.fill(oval(x: eye, y: 11.5, width: 4.6, height: 5), with: .color(colors.eyes))
                    context.fill(oval(x: eye + look, y: 11.5, width: 2.4, height: 3.8), with: .color(.black))
                } else {
                    context.stroke(closedEye(x: eye), with: .color(colors.closedEyes), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                }
            }
        }
        .frame(width: 24, height: 20)
        .accessibilityHidden(true)
    }

    private func triangle(_ first: (Double, Double), _ second: (Double, Double), _ third: (Double, Double)) -> Path {
        Path { path in
            path.move(to: CGPoint(x: first.0, y: first.1))
            path.addLine(to: CGPoint(x: second.0, y: second.1))
            path.addLine(to: CGPoint(x: third.0, y: third.1))
            path.closeSubpath()
        }
    }

    private func oval(x: Double, y: Double, width: Double, height: Double) -> Path {
        Path(ellipseIn: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
    }

    private func closedEye(x: Double) -> Path {
        Path { path in
            path.move(to: CGPoint(x: x - 1.75, y: 11.5))
            path.addQuadCurve(to: CGPoint(x: x + 1.75, y: 11.5), control: CGPoint(x: x, y: 14))
        }
    }
}
