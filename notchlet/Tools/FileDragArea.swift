import SwiftUI

struct FileDragArea: NSViewRepresentable {
    let file: URL
    let onMove: () -> Void
    let onTaken: () -> Void

    func makeNSView(context: Context) -> FileDragView {
        FileDragView()
    }

    func updateNSView(_ view: FileDragView, context: Context) {
        view.file = file
        view.onMove = onMove
        view.onTaken = onTaken
    }
}

final class FileDragView: NSView, NSDraggingSource {
    var file: URL?
    var onMove: () -> Void = {}
    var onTaken: () -> Void = {}

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func mouseDown(with event: NSEvent) {}

    override func mouseDragged(with event: NSEvent) {
        guard let file else { return }
        let mouse = convert(event.locationInWindow, from: nil)
        let item = NSDraggingItem(pasteboardWriter: file as NSURL)
        item.setDraggingFrame(
            NSRect(x: mouse.x - 24, y: mouse.y - 24, width: 48, height: 48),
            contents: NSWorkspace.shared.icon(forFile: file.path)
        )
        beginDraggingSession(with: [item], event: event, source: self)
    }

    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        context == .outsideApplication ? .copy : []
    }

    func draggingSession(_ session: NSDraggingSession, movedTo screenPoint: NSPoint) {
        onMove()
    }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        if operation != [] {
            onTaken()
        }
    }
}
