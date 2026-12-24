import SwiftUI

enum CatFaceStyle {
    case plain
    case headphones
    case glasses
    case tired
    case happy
}

struct CatFace: View {
    let look: Double?
    let colors: PetColors
    var style = CatFaceStyle.plain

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
                if style == .tired {
                    context.fill(Path(CGRect(x: eye - 2.8, y: 8.6, width: 5.6, height: 3)), with: .color(colors.main))
                    context.stroke(eyelid(x: eye), with: .color(colors.closedEyes), style: StrokeStyle(lineWidth: 1, lineCap: .round))
                }
                if style == .glasses {
                    context.stroke(oval(x: eye, y: 11.5, width: 7, height: 7), with: .color(colors.closedEyes), lineWidth: 1.1)
                }
            }
            if style == .glasses {
                context.stroke(line(from: (11.2, 11), to: (12.8, 11)), with: .color(colors.closedEyes), lineWidth: 1.1)
            }
            if style == .headphones {
                drawHeadphones(in: context)
            }
            if style == .happy {
                for cheek in [4.6, 19.4] {
                    context.fill(oval(x: cheek, y: 14.8, width: 3.4, height: 2.2), with: .color(nosePink.opacity(0.6)))
                }
            }
        }
        .frame(width: 24, height: 20)
        .accessibilityHidden(true)
    }

    private func drawHeadphones(in context: GraphicsContext) {
        let band = Path { path in
            path.move(to: CGPoint(x: 2.2, y: 10))
            path.addCurve(to: CGPoint(x: 21.8, y: 10), control1: CGPoint(x: 1.6, y: 0.4), control2: CGPoint(x: 22.4, y: 0.4))
        }
        context.stroke(band, with: .color(colors.closedEyes), lineWidth: 1.6)
        for x in [0.4, 19.8] {
            let cup = CGRect(x: x, y: 8.6, width: 3.8, height: 6.4)
            context.fill(Path(roundedRect: cup, cornerRadius: 1.7), with: .color(colors.closedEyes))
        }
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

    private func eyelid(x: Double) -> Path {
        line(from: (x - 2.2, 11.6), to: (x + 2.2, 11.6))
    }

    private func line(from start: (Double, Double), to end: (Double, Double)) -> Path {
        Path { path in
            path.move(to: CGPoint(x: start.0, y: start.1))
            path.addLine(to: CGPoint(x: end.0, y: end.1))
        }
    }

    private func closedEye(x: Double) -> Path {
        Path { path in
            path.move(to: CGPoint(x: x - 1.75, y: 11.5))
            path.addQuadCurve(to: CGPoint(x: x + 1.75, y: 11.5), control: CGPoint(x: x, y: 14))
        }
    }
}
