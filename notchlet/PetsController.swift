import AppKit
import SwiftUI

@MainActor
final class PetsController {
    static let distanceFromNotch = 80.0...170.0
    private let cat = Pet(kind: .cat, walkingSpeed: 28, runningSpeed: 110, startSide: -1)
    private let robot = Pet(kind: .robot, walkingSpeed: 22, runningSpeed: 85, startSide: 1)
    private let ball = BallModel()
    private let panel = PetPanel()
    private var layout: IslandLayout?
    private var isShowing = false
    private var isPlaying = false
    private var playTask: Task<Void, Never>?
    private var mouseMonitor: Any?
    private var settingTask: Task<Void, Never>?

    func start(islandWidth: @escaping () -> Double) {
        cat.friend = robot
        robot.friend = cat
        cat.islandWidth = islandWidth
        robot.islandWidth = islandWidth
        let hostingView = NSHostingView(rootView: PetStage(pets: [robot.model, cat.model], ball: ball))
        hostingView.sizingOptions = []
        hostingView.safeAreaRegions = []
        panel.contentView = hostingView
        moveToNotch()
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in
            self?.mouseMoved()
        }
        settingTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: UserDefaults.didChangeNotification) {
                self?.update()
            }
        }
    }

    func moveToNotch() {
        hide()
        layout = NSScreen.forIsland.map { IslandLayout(screen: $0) }
        if let layout {
            let width = layout.notchSize.width + (Self.distanceFromNotch.upperBound + 30) * 2
            panel.setFrame(CGRect(
                x: layout.notchCenterX - width / 2,
                y: layout.screenFrame.maxY - layout.notchSize.height,
                width: width,
                height: layout.notchSize.height
            ), display: true)
        }
        update()
    }

    private func update() {
        guard let layout, Setting.pets.isOn else {
            hide()
            return
        }
        guard !isShowing else { return }
        isShowing = true
        panel.orderFrontRegardless()
        cat.start(in: layout)
        robot.start(in: layout)
        startGames(in: layout)
    }

    private func startGames(in layout: IslandLayout) {
        let games = PetGames(cat: cat, robot: robot, ball: ball)
        playTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(20))
            var isBallNext = true
            while !Task.isCancelled {
                if self?.beginPlay() == true {
                    if isBallNext {
                        await games.playBall(notchWidth: layout.notchSize.width)
                    } else {
                        await games.chase(notchWidth: layout.notchSize.width)
                    }
                    guard !Task.isCancelled else { return }
                    isBallNext.toggle()
                    self?.endPlay()
                    try? await Task.sleep(for: .seconds(.random(in: 60...150)))
                } else {
                    try? await Task.sleep(for: .seconds(5))
                }
            }
        }
    }

    private func beginPlay() -> Bool {
        let areReady = [cat, robot].allSatisfy { !$0.model.pose.isMoving && $0.model.pose != .sleeping }
        guard areReady, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return false }
        isPlaying = true
        cat.beginPlay()
        robot.beginPlay()
        return true
    }

    private func endPlay() {
        isPlaying = false
        cat.endPlay()
        robot.endPlay()
    }

    private func stopGames() {
        playTask?.cancel()
        isPlaying = false
        ball.disappear()
    }

    private func hide() {
        isShowing = false
        stopGames()
        cat.stop()
        robot.stop()
        panel.orderOut(nil)
    }

    private func mouseMoved() {
        guard isShowing, let layout else { return }
        if isPlaying {
            let areStill = [cat, robot].allSatisfy { !$0.model.pose.isMoving }
            guard areStill, [cat, robot].contains(where: { $0.isTouched(by: NSEvent.mouseLocation) }) else { return }
            stopGames()
            endPlay()
            startGames(in: layout)
        }
        cat.mouseMoved(to: NSEvent.mouseLocation)
        robot.mouseMoved(to: NSEvent.mouseLocation)
    }
}
