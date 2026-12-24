import AppKit
import SwiftUI

struct SoundWave: NSViewRepresentable {
    let isPlaying: Bool
    let color: Color

    func makeNSView(context: Context) -> SoundWaveView {
        SoundWaveView()
    }

    func updateNSView(_ view: SoundWaveView, context: Context) {
        view.setColor(NSColor(color))
        view.setMoving(isPlaying && !context.environment.accessibilityReduceMotion)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: SoundWaveView, context: Context) -> CGSize? {
        SoundWaveView.size
    }
}

final class SoundWaveView: NSView {
    static let size = CGSize(width: 18.5, height: 16)
    private let heights = [8.0, 13.0, 16.0, 11.0, 7.0]
    private let durations = [0.46, 0.38, 0.52, 0.42, 0.35]
    private let bars = (0..<5).map { _ in CALayer() }
    private var isMoving = false

    init() {
        super.init(frame: CGRect(origin: .zero, size: Self.size))
        wantsLayer = true
        for (index, bar) in bars.enumerated() {
            bar.frame = CGRect(
                x: Double(index) * 4,
                y: (Self.size.height - heights[index]) / 2,
                width: 2.5,
                height: heights[index]
            )
            bar.cornerRadius = 1.25
            layer?.addSublayer(bar)
        }
    }

    required init?(coder: NSCoder) {
        nil
    }

    func setColor(_ color: NSColor) {
        bars.forEach { $0.backgroundColor = color.cgColor }
    }

    func setMoving(_ shouldMove: Bool) {
        guard shouldMove != isMoving else { return }
        isMoving = shouldMove
        for (index, bar) in bars.enumerated() {
            if shouldMove {
                bar.add(bounce(height: heights[index], duration: durations[index]), forKey: "bounce")
            } else {
                bar.removeAnimation(forKey: "bounce")
            }
        }
    }

    private func bounce(height: Double, duration: Double) -> CABasicAnimation {
        let animation = CABasicAnimation(keyPath: "bounds.size.height")
        animation.fromValue = height * 0.3
        animation.toValue = height
        animation.duration = duration
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        animation.isRemovedOnCompletion = false
        animation.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 30, preferred: 30)
        return animation
    }
}
