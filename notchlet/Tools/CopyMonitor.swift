import AppKit

@MainActor
final class CopyMonitor {
    private let pasteboard = NSPasteboard.general
    private let onCopy: (String) -> Void
    private let onBlock: (Bool) -> Void
    private var lastChangeCount = 0
    private var task: Task<Void, Never>?

    init(onCopy: @escaping (String) -> Void, onBlock: @escaping (Bool) -> Void) {
        self.onCopy = onCopy
        self.onBlock = onBlock
    }

    func start() {
        lastChangeCount = pasteboard.changeCount
        task = Task { [weak self] in
            while !Task.isCancelled {
                self?.check()
                try? await Task.sleep(for: .seconds(1), tolerance: .seconds(0.5))
            }
        }
    }

    func stop() {
        task?.cancel()
    }

    func copy(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        lastChangeCount = pasteboard.changeCount
    }

    private func check() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        onBlock(isBlocked)
        guard !isBlocked,
              pasteboard.types?.contains(.fileURL) != true,
              let text = pasteboard.string(forType: .string) else { return }
        onCopy(text)
    }

    private var isBlocked: Bool {
        guard #available(macOS 15.4, *) else { return false }
        return pasteboard.accessBehavior == .ask || pasteboard.accessBehavior == .alwaysDeny
    }
}
