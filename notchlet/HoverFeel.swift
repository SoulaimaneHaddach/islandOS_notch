import AppKit

@MainActor
enum HoverFeel {
    static let pauseInMilliseconds = 80

    static func play() {
        guard Setting.hoverFeel.isOn else { return }
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        pauseCursor()
    }

    private static func pauseCursor() {
        guard let position = CGEvent(source: nil)?.location else { return }
        CGWarpMouseCursorPosition(position)
        Task {
            try? await Task.sleep(for: .milliseconds(pauseInMilliseconds))
            CGAssociateMouseAndMouseCursorPosition(1)
        }
    }
}
