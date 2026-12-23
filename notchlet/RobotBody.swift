import SwiftUI

struct RobotBody: View {
    let pose: PetPose
    let look: Double
    let colors: PetColors

    private let screen = Color(red: 0.08, green: 0.13, blue: 0.19)
    private let glow = Color(red: 0.37, green: 0.94, blue: 0.88)
    private let lamp = Color(red: 1, green: 0.81, blue: 0.36)
    private let heart = Color(red: 1, green: 0.56, blue: 0.64)

    var body: some View {
        TimelineView(.animation(minimumInterval: pose.frameTime, paused: !isAnimated)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            Canvas { context, _ in draw(in: context, time: time) }
        }
        .frame(width: 40, height: 26)
        .accessibilityHidden(true)
    }

    private var isAnimated: Bool {
        pose.isMoving || pose == .busy || isSwaying
    }

    private var isSwaying: Bool {
        pose == .dancing || pose == .happy
    }

    private func draw(in context: GraphicsContext, time: TimeInterval) {
        let step = pose.isMoving ? sin(time * (pose == .running ? 26 : 14)) : 0
        if pose != .sleeping {
            drawLine(in: context, color: colors.limbs, width: 3, from: (17, 20), to: (17, 24.3 - max(0, step) * 2.2))
            drawLine(in: context, color: colors.limbs, width: 3, from: (23, 20), to: (23, 24.3 - max(0, -step) * 2.2))
        }
        let beat = isSwaying ? sin(time * 7) : 0
        var top = context
        top.translateBy(x: 20, y: 24)
        top.rotate(by: .degrees(beat * (pose == .happy ? 3 : 6)))
        top.translateBy(x: -20, y: -24)
        top.translateBy(x: 0, y: pose == .sleeping ? 2.6 : abs(beat) - abs(step) * 0.8)
        drawArms(in: top, time: time, beat: beat)
        drawTop(in: top)
    }

    private func drawArms(in context: GraphicsContext, time: TimeInterval, beat: Double) {
        var left = (x: 11.5, y: 20.5)
        var right = (x: 28.5, y: 20.5)
        switch pose {
        case .dancing:
            left = (9.5, 15 + beat * 3.5)
            right = (30.5, 15 - beat * 3.5)
        case .happy:
            left = (9.5, 13 + beat)
            right = (30.5, 13 + beat)
        case .busy:
            right = (31 + sin(time * 9) * 1.4, 12.5)
        default:
            break
        }
        drawLine(in: context, color: colors.limbs, width: 2.4, from: (14.5, 17.5), to: left)
        drawLine(in: context, color: colors.limbs, width: 2.4, from: (25.5, 17.5), to: right)
    }

    private func drawTop(in context: GraphicsContext) {
        let isAsleep = pose == .sleeping
        drawLine(in: context, color: colors.limbs, width: 1.2, from: (20, 4), to: (20, 2))
        drawBox(in: context, color: isAsleep ? colors.limbs : lamp, x: 18.5, y: 0.3, width: 3, height: 3, radius: 1.5)
        drawBox(in: context, color: colors.detail, x: 14, y: 14.5, width: 12, height: 8, radius: 2.6)
        drawBox(in: context, color: colors.main, x: 11, y: 3.8, width: 18, height: 11.6, radius: 3.8)
        drawBox(in: context, color: screen, x: 13, y: 5.8, width: 14, height: 7.6, radius: 2.4)
        for eye in [17.0, 23.0] {
            drawEye(in: context, x: eye)
        }
        if pose == .focusing {
            drawLine(in: context, color: .white, width: 0.8, from: (19.7, 9.4), to: (20.3, 9.4))
        }
        if pose == .dancing {
            drawHeadphones(in: context)
        }
        drawBox(in: context, color: heart, x: 18.7, y: 17.3, width: 2.6, height: 2.6, radius: 1.3)
    }

    private func drawEye(in context: GraphicsContext, x: Double) {
        let turn = (pose.isMoving ? 1 : look) * 1.4
        switch pose {
        case .sleeping:
            drawLine(in: context, color: glow, width: 1.1, from: (x - 1.3, 10), to: (x + 1.3, 10))
        case .tired:
            drawBox(in: context, color: glow, x: x - 1.3 + turn, y: 9.6, width: 2.6, height: 1.8, radius: 0.8)
        case .dancing, .happy:
            drawLine(in: context, color: glow, width: 1.1, from: (x - 1.4, 10.4), to: (x, 8.6))
            drawLine(in: context, color: glow, width: 1.1, from: (x, 8.6), to: (x + 1.4, 10.4))
        default:
            drawBox(in: context, color: glow, x: x - 1.1 + turn, y: 7.7, width: 2.2, height: 3.7, radius: 1.1)
        }
        if pose == .focusing {
            let lens = CGRect(x: x - 2.7, y: 6.8, width: 5.4, height: 5.4)
            context.stroke(Path(ellipseIn: lens), with: .color(.white), lineWidth: 0.8)
        }
    }

    private func drawHeadphones(in context: GraphicsContext) {
        let band = Path { path in
            path.move(to: CGPoint(x: 10.8, y: 8))
            path.addCurve(to: CGPoint(x: 29.2, y: 8), control1: CGPoint(x: 10.4, y: 0.6), control2: CGPoint(x: 29.6, y: 0.6))
        }
        context.stroke(band, with: .color(colors.closedEyes), lineWidth: 1.3)
        drawBox(in: context, color: colors.closedEyes, x: 9.4, y: 7, width: 2.8, height: 5.4, radius: 1.2)
        drawBox(in: context, color: colors.closedEyes, x: 27.8, y: 7, width: 2.8, height: 5.4, radius: 1.2)
    }

    private func drawBox(
        in context: GraphicsContext,
        color: Color,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        radius: Double
    ) {
        let box = CGRect(x: x, y: y, width: width, height: height)
        context.fill(Path(roundedRect: box, cornerRadius: radius), with: .color(color))
    }

    private func drawLine(
        in context: GraphicsContext,
        color: Color,
        width: Double,
        from start: (x: Double, y: Double),
        to end: (x: Double, y: Double)
    ) {
        let line = Path { path in
            path.move(to: CGPoint(x: start.x, y: start.y))
            path.addLine(to: CGPoint(x: end.x, y: end.y))
        }
        context.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}
