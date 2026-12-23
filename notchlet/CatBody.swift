import SwiftUI

struct CatBody: View {
    let pose: PetPose
    let look: Double
    let colors: PetColors

    var body: some View {
        ZStack(alignment: .topLeading) {
            switch pose {
            case .walking, .running:
                TimelineView(.animation(minimumInterval: pose.frameTime)) { context in
                    let step = context.date.timeIntervalSinceReferenceDate * (pose == .running ? 34 : 18)
                    Canvas { context, _ in drawWalking(in: context, step: step) }
                }
                face(x: 20.5, y: 2.5, look: 0.6)
            case .sitting, .focusing, .tired:
                Canvas { context, _ in drawSitting(in: context) }
                face(x: 10.5, y: -0.5, look: look, style: sittingStyle)
            case .dancing, .happy:
                TimelineView(.animation(minimumInterval: pose.frameTime)) { context in
                    let beat = sin(context.date.timeIntervalSinceReferenceDate * (pose == .happy ? 5 : 7))
                    ZStack(alignment: .topLeading) {
                        Canvas { context, _ in drawSitting(in: context) }
                        face(x: 10.5, y: -0.5 + abs(beat) * 1.4, look: nil, style: pose == .happy ? .happy : .headphones)
                    }
                    .rotationEffect(.degrees(beat * (pose == .happy ? 3 : 6)), anchor: .bottom)
                }
            case .sleeping:
                Canvas { context, _ in drawLying(in: context) }
                face(x: 18.5, y: 11.2, look: nil)
                Canvas { context, _ in drawSleepingTail(in: context) }
            case .busy:
                Canvas { context, _ in drawSitting(in: context) }
                face(x: 10.5, y: -0.5, look: nil)
                TimelineView(.animation(minimumInterval: pose.frameTime)) { context in
                    let step = context.date.timeIntervalSinceReferenceDate * 7
                    Canvas { context, _ in drawPaw(in: context, step: step) }
                }
            }
        }
        .frame(width: 40, height: 26)
        .accessibilityHidden(true)
    }

    private var sittingStyle: CatFaceStyle {
        switch pose {
        case .focusing: .glasses
        case .tired: .tired
        default: .plain
        }
    }

    private func face(x: Double, y: Double, look: Double?, style: CatFaceStyle = .plain) -> some View {
        CatFace(look: look, colors: colors, style: style)
            .scaleEffect(0.72, anchor: .topLeading)
            .offset(x: x, y: y)
    }

    private func drawWalking(in context: GraphicsContext, step: Double) {
        drawLine(in: context, color: colors.main, width: 2.6, from: (8, 14), bend: (1, 13), to: (3, 5 + sin(step / 2)))
        drawLeg(in: context, color: colors.detail, x: 11, step: step + .pi)
        drawLeg(in: context, color: colors.detail, x: 25, step: step)
        drawLeg(in: context, color: colors.main, x: 9, step: step)
        drawLeg(in: context, color: colors.main, x: 23, step: step + .pi)
        let back = CGRect(x: 6.5, y: 10.5, width: 21, height: 9.5)
        context.fill(Path(roundedRect: back, cornerRadius: 4.75), with: .color(colors.main))
        for x in [11, 14.5, 18] {
            drawLine(in: context, color: colors.detail, width: 1.2, from: (x, 11), bend: (x, 12.5), to: (x, 14))
        }
    }

    private func drawSitting(in context: GraphicsContext) {
        drawLine(in: context, color: colors.main, width: 2.6, from: (12, 23.5), bend: (4, 25), to: (4.5, 19))
        let back = Path { path in
            path.move(to: CGPoint(x: 14, y: 11))
            path.addCurve(to: CGPoint(x: 12, y: 25.8), control1: CGPoint(x: 8, y: 14), control2: CGPoint(x: 8, y: 25.8))
            path.addLine(to: CGPoint(x: 25, y: 25.8))
            path.addCurve(to: CGPoint(x: 23, y: 11), control1: CGPoint(x: 27, y: 24), control2: CGPoint(x: 26, y: 14))
            path.closeSubpath()
        }
        context.fill(back, with: .color(colors.main))
        for y in [17, 19.5, 22] {
            drawLine(in: context, color: colors.detail, width: 1.2, from: (10.2, y), bend: (11.5, y), to: (12.8, y))
        }
        drawLine(in: context, color: colors.detail, width: 0.8, from: (21, 21), bend: (21, 23), to: (21, 25.5))
    }

    private func drawLying(in context: GraphicsContext) {
        let back = Path { path in
            path.move(to: CGPoint(x: 5, y: 25.8))
            path.addCurve(to: CGPoint(x: 30, y: 17), control1: CGPoint(x: 2, y: 13), control2: CGPoint(x: 22, y: 11))
            path.addLine(to: CGPoint(x: 33, y: 25.8))
            path.closeSubpath()
        }
        context.fill(back, with: .color(colors.main))
        for x in [11, 14.5, 18] {
            drawLine(in: context, color: colors.detail, width: 1.2, from: (x, 15.2), bend: (x, 16.5), to: (x, 18))
        }
    }

    private func drawSleepingTail(in context: GraphicsContext) {
        drawOutlinedLine(in: context, from: (5.5, 23), bend: (8, 25.6), to: (19, 24.6))
    }

    private func drawPaw(in context: GraphicsContext, step: Double) {
        drawOutlinedLine(in: context, from: (24, 20.5), bend: (28.5, 18.5), to: (23.5, 12.8 + sin(step) * 1.3))
        let tongue = CGRect(x: 19.5, y: 11, width: 2.2, height: 1.6)
        context.fill(Path(ellipseIn: tongue), with: .color(Color(red: 1, green: 0.44, blue: 0.54)))
    }

    private func drawOutlinedLine(
        in context: GraphicsContext,
        from start: (x: Double, y: Double),
        bend: (x: Double, y: Double),
        to end: (x: Double, y: Double)
    ) {
        drawLine(in: context, color: colors.detail, width: 3.6, from: start, bend: bend, to: end)
        drawLine(in: context, color: colors.main, width: 2.6, from: start, bend: bend, to: end)
    }

    private func drawLeg(in context: GraphicsContext, color: Color, x: Double, step: Double) {
        drawLine(in: context, color: color, width: 2.8, from: (x, 18), bend: (x, 21), to: (x + sin(step) * 2.4, 24.4))
    }

    private func drawLine(
        in context: GraphicsContext,
        color: Color,
        width: Double,
        from start: (x: Double, y: Double),
        bend: (x: Double, y: Double),
        to end: (x: Double, y: Double)
    ) {
        let line = Path { path in
            path.move(to: CGPoint(x: start.x, y: start.y))
            path.addQuadCurve(to: CGPoint(x: end.x, y: end.y), control: CGPoint(x: bend.x, y: bend.y))
        }
        context.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}
