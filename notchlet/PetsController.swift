import AppKit
import SwiftUI

@MainActor
final class PetsController {
    static let distanceFromNotch = 80.0...210.0
    private let pets = [
        Pet(kind: .robot, walkingSpeed: 22, runningSpeed: 85, startSide: 1),
        Pet(kind: .whiteCat, walkingSpeed: 25, runningSpeed: 120, startSide: 1),
        Pet(kind: .orangeCat, walkingSpeed: 28, runningSpeed: 110, startSide: -1)
    ]
    private var players: [Pet] = []
    private let ball = BallModel()
    private let panel = PetPanel()
    private var layout: IslandLayout?
    private var playTask: Task<Void, Never>?
    private var mouseMonitor: Any?
    private var settingTask: Task<Void, Never>?

    private var activePets: [Pet] {
        pets.filter(\.isActive)
    }

    func start(islandWidth: @escaping () -> Double) {
        for pet in pets {
            pet.friends = { [weak self] in self?.pets ?? [] }
            pet.islandWidth = islandWidth
        }
        let hostingView = NSHostingView(rootView: PetStage(pets: pets.map(\.model), ball: ball))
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
        guard let layout else { return }
        for pet in pets where pet.isActive != pet.model.kind.setting.isOn {
            if pet.isActive {
                if players.contains(where: { $0 === pet }) {
                    restartGames(in: layout)
                }
                pet.stop()
            } else {
                pet.start(in: layout)
            }
        }
        if activePets.isEmpty {
            hide()
        } else if playTask == nil {
            panel.orderFrontRegardless()
            startGames(in: layout)
        }
    }

    private func startGames(in layout: IslandLayout) {
        playTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(20))
            var isBallNext = true
            while !Task.isCancelled {
                if let self, self.beginPlay() {
                    await self.play(isBall: isBallNext, notchWidth: layout.notchSize.width)
                    guard !Task.isCancelled else { return }
                    isBallNext.toggle()
                    self.endPlay()
                    try? await Task.sleep(for: .seconds(.random(in: 60...150)))
                } else {
                    try? await Task.sleep(for: .seconds(5))
                }
            }
        }
    }

    private func beginPlay() -> Bool {
        let ready = activePets.filter { !$0.model.pose.isMoving && $0.model.pose != .sleeping }
        guard ready.count >= 2, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return false }
        players = Array(ready.shuffled().prefix(2))
        players.forEach { $0.beginPlay() }
        return true
    }

    private func play(isBall: Bool, notchWidth: Double) async {
        let games = PetGames(first: players[0], second: players[1], ball: ball)
        guard isBall else {
            await games.chase(notchWidth: notchWidth)
            return
        }
        let watcher = activePets.first { pet in !players.contains { $0 === pet } }
        let crowdedSide = watcher?.model.position ?? -players[0].model.position
        await games.playBall(side: crowdedSide < 0 ? 1 : -1, notchWidth: notchWidth)
    }

    private func endPlay() {
        players.forEach { $0.endPlay() }
        players = []
    }

    private func stopGames() {
        playTask?.cancel()
        playTask = nil
        ball.disappear()
        endPlay()
    }

    private func restartGames(in layout: IslandLayout) {
        stopGames()
        startGames(in: layout)
    }

    private func hide() {
        stopGames()
        pets.forEach { $0.stop() }
        panel.orderOut(nil)
    }

    private func mouseMoved() {
        guard let layout else { return }
        let mouse = NSEvent.mouseLocation
        let areStill = players.allSatisfy { !$0.model.pose.isMoving }
        if areStill, players.contains(where: { $0.isTouched(by: mouse) }) {
            restartGames(in: layout)
        }
        for pet in activePets where !players.contains(where: { $0 === pet }) {
            pet.mouseMoved(to: mouse)
        }
    }
}
