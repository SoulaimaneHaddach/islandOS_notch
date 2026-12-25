import SwiftUI

struct IslandShape: Shape {
    // Shared by the normal island and the lock screen, so both always look the same.
    static let notch = IslandShape(topRadius: 0, bottomRadius: 10)
    static let wide = IslandShape(topRadius: 8, bottomRadius: 12)

    var topRadius: CGFloat
    var bottomRadius: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(topRadius, bottomRadius) }
        set {
            topRadius = newValue.first
            bottomRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let topLeft = CGPoint(x: rect.minX, y: rect.minY)
        let topRight = CGPoint(x: rect.maxX, y: rect.minY)
        let bottomLeft = CGPoint(x: rect.minX, y: rect.maxY)
        let bottomRight = CGPoint(x: rect.maxX, y: rect.maxY)
        var path = Path()
        path.move(to: topLeft)
        path.addSmoothCorner(at: topLeft, from: .left, to: .down, radius: topRadius)
        path.addSmoothCorner(at: bottomLeft, from: .up, to: .right, radius: bottomRadius)
        path.addSmoothCorner(at: bottomRight, from: .left, to: .up, radius: bottomRadius)
        path.addSmoothCorner(at: topRight, from: .down, to: .right, radius: topRadius)
        path.closeSubpath()
        return path
    }
}

private extension CGVector {
    static let left = CGVector(dx: -1, dy: 0)
    static let right = CGVector(dx: 1, dy: 0)
    static let up = CGVector(dx: 0, dy: -1)
    static let down = CGVector(dx: 0, dy: 1)
}

private extension Path {
    mutating func addSmoothCorner(at corner: CGPoint, from start: CGVector, to end: CGVector, radius: CGFloat) {
        let radius = max(0, radius)
        func point(_ before: CGFloat, _ after: CGFloat) -> CGPoint {
            CGPoint(
                x: corner.x + (start.dx * before + end.dx * after) * radius,
                y: corner.y + (start.dy * before + end.dy * after) * radius
            )
        }
        addLine(to: point(1.529, 0))
        addCurve(to: point(0.631, 0.075), control1: point(1.088, 0), control2: point(0.868, 0))
        addCurve(to: point(0.075, 0.631), control1: point(0.373, 0.169), control2: point(0.169, 0.373))
        addCurve(to: point(0, 1.529), control1: point(0, 0.868), control2: point(0, 1.088))
    }
}
