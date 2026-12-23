import AppKit

@MainActor
final class FileDragMonitor {
    private let pasteboard = NSPasteboard(name: .drag)
    private let onMove: () -> Void
    private let onEnd: () -> Void
    private var lastChangeCount = 0
    private var isDraggingFile = false
    private var monitors: [Any] = []

    init(onMove: @escaping () -> Void, onEnd: @escaping () -> Void) {
        self.onMove = onMove
        self.onEnd = onEnd
    }

    func start() {
        lastChangeCount = pasteboard.changeCount
        let drag = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDragged) { [weak self] _ in
            self?.dragMoved()
        }
        let endEvents: NSEvent.EventTypeMask = [.leftMouseDown, .leftMouseUp, .mouseMoved]
        let globalEnd = NSEvent.addGlobalMonitorForEvents(matching: endEvents) { [weak self] event in
            self?.dragEnded(isClick: event.type != .mouseMoved)
        }
        let localEnd = NSEvent.addLocalMonitorForEvents(matching: endEvents) { [weak self] event in
            self?.dragEnded(isClick: event.type != .mouseMoved)
            return event
        }
        monitors = [drag, globalEnd, localEnd].compactMap { $0 }
    }

    private func dragMoved() {
        if !isDraggingFile {
            guard pasteboard.changeCount != lastChangeCount,
                  pasteboard.types?.contains(.fileURL) == true else { return }
            isDraggingFile = true
        }
        onMove()
    }

    private func dragEnded(isClick: Bool) {
        guard isClick || isDraggingFile else { return }
        lastChangeCount = pasteboard.changeCount
        guard isDraggingFile else { return }
        isDraggingFile = false
        onEnd()
    }
}
