import AppKit
import SwiftUI

@MainActor
final class PetsController {
    static let distanceFromNotch = 80.0...170.0
    private let scarySpeed = 1000.0
    private let pets = [Pet(friend: .first), Pet(friend: .second)]
    private var isPlaying = false
    private var mood = PetMood.normal
    private let ball = BallModel()
    private let panel = PetPanel()
    private var layout: IslandLayout?
    private var playTask: Task<Void, Never>?
    private var mouseMonitors: [Any] = []
    private var lastMove: (position: CGPoint, time: TimeInterval)?
    private var settingTask: Task<Void, Never>?

    func start(islandWidth: @escaping () -> Double) {
        pets[0].friend = pets[1]
        pets[1].friend = pets[0]
        pets.forEach { $0.islandWidth = islandWidth }
        let hostingView = NSHostingView(rootView: PetStage(pets: pets.map(\.model), ball: ball))
        hostingView.sizingOptions = []
        hostingView.safeAreaRegions = []
        panel.contentView = hostingView
        moveToNotch()
        watchMouse()
        settingTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: UserDefaults.didChangeNotification) {
                self?.update()
            }
        }
    }

    func setMood(_ mood: PetMood) {
        self.mood = mood
        pets.forEach { $0.setMood(mood, isPlaying: isPlaying) }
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

    private func watchMouse() {
        let moves = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            self?.mouseMoved(at: event.timestamp)
        }
        let clicks = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] _ in
            self?.mouseClicked()
        }
        mouseMonitors = [moves, clicks].compactMap { $0 }
    }

    private func update() {
        guard let layout else { return }
        for pet in pets {
            let kind = pet.model.friend.kind
            let color = pet.model.friend.color
            if pet.model.kind != kind {
                pet.model.kind = kind
            }
            if pet.model.color != color {
                pet.model.color = color
            }
            if kind == .nobody, pet.isActive {
                if isPlaying {
                    restartGames(in: layout)
                }
                pet.stop()
            } else if kind != .nobody, !pet.isActive {
                pet.start(in: layout)
            }
        }
        if pets.allSatisfy({ !$0.isActive }) {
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
        let areReady = pets.allSatisfy { $0.isActive && !$0.model.pose.isMoving && $0.model.pose != .sleeping }
        guard areReady, mood.isActive, !Pet.isSavingPower else { return false }
        isPlaying = true
        pets.forEach { $0.beginPlay() }
        return true
    }

    private func play(isBall: Bool, notchWidth: Double) async {
        let players = pets.shuffled()
        let games = PetGames(first: players[0], second: players[1], ball: ball)
        if isBall {
            await games.playBall(notchWidth: notchWidth)
        } else {
            await games.chase(notchWidth: notchWidth)
        }
    }

    private func endPlay() {
        guard isPlaying else { return }
        isPlaying = false
        pets.forEach { $0.endPlay() }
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

    private func mouseMoved(at time: TimeInterval) {
        guard let layout else { return }
        let mouse = NSEvent.mouseLocation
        let isFast = speed(to: mouse, at: time) > scarySpeed
        lastMove = (mouse, time)
        if isPlaying {
            guard isFast, canStopGame, pets.contains(where: { $0.isTouched(by: mouse) }) else { return }
            restartGames(in: layout)
        }
        pets.forEach { $0.mouseMoved(to: mouse, isFast: isFast) }
    }

    private func mouseClicked() {
        let mouse = NSEvent.mouseLocation
        guard let layout, let pet = pets.first(where: { $0.isTouched(by: mouse) }) else { return }
        if isPlaying {
            guard canStopGame else { return }
            restartGames(in: layout)
        }
        pet.cuddle()
    }

    private var canStopGame: Bool {
        pets.allSatisfy { !$0.model.pose.isMoving }
    }

    private func speed(to mouse: CGPoint, at time: TimeInterval) -> Double {
        guard let lastMove, time > lastMove.time else { return 0 }
        return hypot(mouse.x - lastMove.position.x, mouse.y - lastMove.position.y) / (time - lastMove.time)
    }
}
