import AppKit
import Observation

@MainActor
@Observable
final class LockScreenModel {
    var isUnlocked = false
    var isLeaving = false
    var isScreenOn = true
}

@MainActor
final class LockScreenController: NSObject {
    private let islandModel: IslandModel
    private let sendMusicCommand: (MusicCommand) -> Void
    private let onLock: () -> Void
    private let space = LockScreenSpace()
    private var lockModel = LockScreenModel()
    private var lockPanel: LockScreenPanel?
    private var musicPanel: LockScreenPanel?
    private var closeTask: Task<Void, Never>?

    var isShown: Bool {
        lockPanel != nil || musicPanel != nil
    }

    init(
        islandModel: IslandModel,
        sendMusicCommand: @escaping (MusicCommand) -> Void,
        onLock: @escaping () -> Void
    ) {
        self.islandModel = islandModel
        self.sendMusicCommand = sendMusicCommand
        self.onLock = onLock
        super.init()
    }

    func start() {
        let macOS = DistributedNotificationCenter.default()
        macOS.addObserver(
            self,
            selector: #selector(screenLocked),
            name: Notification.Name("com.apple.screenIsLocked"),
            object: nil,
            suspensionBehavior: .deliverImmediately
        )
        macOS.addObserver(
            self,
            selector: #selector(screenUnlocked),
            name: Notification.Name("com.apple.screenIsUnlocked"),
            object: nil,
            suspensionBehavior: .deliverImmediately
        )
        let workspace = NSWorkspace.shared.notificationCenter
        workspace.addObserver(self, selector: #selector(screenSlept), name: NSWorkspace.screensDidSleepNotification, object: nil)
        workspace.addObserver(self, selector: #selector(screenWoke), name: NSWorkspace.screensDidWakeNotification, object: nil)
    }

    func moveToNotch() {
        guard isShown, let screen = NSScreen.forIsland else { return }
        lockPanel?.setFrame(lockFrame(on: screen), display: true)
        musicPanel?.setFrame(LockScreenMusic.windowFrame(on: screen.frame), display: true)
    }

    private func lockFrame(on screen: NSScreen) -> CGRect {
        let layout = IslandLayout(screen: screen)
        let island = layout.frame(for: layout.wideSize)
        let margin = LockScreenView.margin
        return CGRect(
            x: island.minX - margin,
            y: island.minY - margin,
            width: island.width + margin * 2,
            height: island.height + margin
        )
    }

    @objc private func screenLocked() {
        close()
        guard let screen = NSScreen.forIsland else { return }
        // The screen can turn off before the Mac locks, so keep what we know about it.
        let isScreenOn = lockModel.isScreenOn
        lockModel = LockScreenModel()
        lockModel.isScreenOn = isScreenOn
        if Setting.lockScreenLock.isOn {
            lockPanel = LockScreenPanel(view: LockScreenView(island: islandModel, lock: lockModel), frame: lockFrame(on: screen))
        }
        if Setting.lockScreenMusic.isOn {
            musicPanel = LockScreenPanel(
                view: LockScreenMusic(island: islandModel, lock: lockModel, send: sendMusicCommand),
                frame: LockScreenMusic.windowFrame(on: screen.frame)
            )
        }
        for panel in [lockPanel, musicPanel].compactMap({ $0 }) {
            panel.orderFrontRegardless()
            space.add(panel)
        }
        if isShown {
            onLock()
        }
    }

    @objc private func screenUnlocked() {
        guard isShown else { return }
        lockModel.isUnlocked = true
        closeTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(0.5))
            guard !Task.isCancelled else { return }
            self?.lockModel.isLeaving = true
            try? await Task.sleep(for: .seconds(0.35))
            guard !Task.isCancelled else { return }
            self?.close()
        }
    }

    @objc private func screenSlept() {
        lockModel.isScreenOn = false
    }

    @objc private func screenWoke() {
        lockModel.isScreenOn = true
    }

    private func close() {
        closeTask?.cancel()
        closeTask = nil
        lockPanel?.orderOut(nil)
        musicPanel?.orderOut(nil)
        lockPanel = nil
        musicPanel = nil
    }
}
