import SwiftUI

struct RobotBody: View {
    let pose: PetPose
    let look: Double

    private let shell = Color(red: 0.84, green: 0.88, blue: 0.94)
    private let chest = Color(red: 0.66, green: 0.74, blue: 0.86)
    private let metal = Color(red: 0.4, green: 0.48, blue: 0.62)
    private let screen = Color(red: 0.08, green: 0.13, blue: 0.19)
    private let glow = Color(red: 0.37, green: 0.94, blue: 0.88)
    private let lamp = Color(red: 1, green: 0.81, blue: 0.36)
    private let heart = Color(red: 1, green: 0.56, blue: 0.64)

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24, paused: !isAnimated)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            Canvas { context, _ in draw(in: context, time: time) }
        }
        .frame(width: 40, height: 26)
        .accessibilityHidden(true)
    }

    private var isAnimated: Bool {
        pose.isMoving || pose == .busy
    }

    private func draw(in context: GraphicsContext, time: TimeInterval) {
        let step = pose.isMoving ? sin(time * (pose == .running ? 26 : 14)) : 0
        if pose != .sleeping {
            drawLine(in: context, color: metal, width: 3, from: (17, 20), to: (17, 24.3 - max(0, step) * 2.2))
            drawLine(in: context, color: metal, width: 3, from: (23, 20), to: (23, 24.3 - max(0, -step) * 2.2))
        }
        var top = context
        top.translateBy(x: 0, y: pose == .sleeping ? 2.6 : -abs(step) * 0.8)
        drawTop(in: top, wave: pose == .busy ? sin(time * 9) * 1.4 : nil)
    }

    private func drawTop(in context: GraphicsContext, wave: Double?) {
        let isAsleep = pose == .sleeping
        drawLine(in: context, color: metal, width: 1.2, from: (20, 4), to: (20, 2))
        drawBox(in: context, color: isAsleep ? metal : lamp, x: 18.5, y: 0.3, width: 3, height: 3, radius: 1.5)
        drawLine(in: context, color: metal, width: 2.4, from: (14.5, 17.5), to: (11.5, 20.5))
        if let wave {
            drawLine(in: context, color: metal, width: 2.4, from: (25.5, 17.5), to: (31 + wave, 12.5))
        } else {
            drawLine(in: context, color: metal, width: 2.4, from: (25.5, 17.5), to: (28.5, 20.5))
        }
        drawBox(in: context, color: chest, x: 14, y: 14.5, width: 12, height: 8, radius: 2.6)
        drawBox(in: context, color: shell, x: 11, y: 3.8, width: 18, height: 11.6, radius: 3.8)
        drawBox(in: context, color: screen, x: 13, y: 5.8, width: 14, height: 7.6, radius: 2.4)
        for eye in [17.0, 23.0] {
            if isAsleep {
                drawLine(in: context, color: glow, width: 1.1, from: (eye - 1.3, 10), to: (eye + 1.3, 10))
            } else {
                let turn = (pose.isMoving ? 1 : look) * 1.4
                drawBox(in: context, color: glow, x: eye - 1.1 + turn, y: 7.7, width: 2.2, height: 3.7, radius: 1.1)
            }
        }
        drawBox(in: context, color: heart, x: 18.7, y: 17.3, width: 2.6, height: 2.6, radius: 1.3)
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
