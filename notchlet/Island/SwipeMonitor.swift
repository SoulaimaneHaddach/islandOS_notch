import AppKit

@MainActor
final class SwipeMonitor {
    private let neededDistance = 60.0
    private let canSwipe: () -> Bool
    private let onMove: (Double) -> Void
    private let onSwipe: (_ isLeft: Bool) -> Void
    private var isSwiping = false
    private var across = 0.0
    private var down = 0.0
    private var monitor: Any?

    init(
        canSwipe: @escaping () -> Bool,
        onMove: @escaping (Double) -> Void,
        onSwipe: @escaping (_ isLeft: Bool) -> Void
    ) {
        self.canSwipe = canSwipe
        self.onMove = onMove
        self.onSwipe = onSwipe
    }

    func start() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            self?.scrolled(event)
            return event
        }
    }

    private func scrolled(_ event: NSEvent) {
        if event.phase.contains(.began) {
            isSwiping = canSwipe()
            across = 0
            down = 0
        }
        guard isSwiping else { return }
        if event.phase.contains(.ended) || event.phase.contains(.cancelled) || !canSwipe() {
            isSwiping = false
            onMove(0)
            return
        }
        across += event.isDirectionInvertedFromDevice ? event.scrollingDeltaX : -event.scrollingDeltaX
        down += event.scrollingDeltaY
        guard abs(across) > abs(down) * 1.5 else { return }
        if abs(across) > neededDistance {
            isSwiping = false
            onSwipe(across < 0)
        } else {
            onMove(across)
        }
    }
}
