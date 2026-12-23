import AppKit
import SwiftUI

@MainActor
final class Pet {
    let model: PetModel
    var friends: () -> [Pet] = { [] }
    var islandWidth: () -> Double = { 0 }
    private let hiddenDepth = 24.0
    private let peekDepth = 2.0
    private let walkingSpeed: Double
    private let runningSpeed: Double
    private let startSide: Double
    private var layout: IslandLayout?
    private var lifeTask: Task<Void, Never>?

    var isActive: Bool {
        layout != nil
    }

    init(kind: PetKind, walkingSpeed: Double, runningSpeed: Double, startSide: Double) {
        model = PetModel(kind: kind)
        self.walkingSpeed = walkingSpeed
        self.runningSpeed = runningSpeed
        self.startSide = startSide
    }

    func start(in layout: IslandLayout) {
        model.position = freeSpot(in: layout, side: startSide)
        self.layout = layout
        model.isVisible = true
        model.isFacingLeft = startSide > 0
        startLife(in: layout, isScared: false)
    }

    func stop() {
        lifeTask?.cancel()
        model.pose = .sitting
        model.isVisible = false
        layout = nil
    }

    func beginPlay() {
        lifeTask?.cancel()
        model.pose = .sitting
        model.mouseDirection = nil
    }

    func endPlay() {
        guard let layout else { return }
        startLife(in: layout, isScared: false)
    }

    func face(_ position: Double) {
        model.isFacingLeft = position < model.position
    }

    func hop() async {
        withAnimation(.easeOut(duration: 0.12)) {
            model.jumpHeight = 4
        }
        try? await Task.sleep(for: .seconds(0.12))
        withAnimation(.easeIn(duration: 0.12)) {
            model.jumpHeight = 0
        }
        try? await Task.sleep(for: .seconds(0.12))
    }

    func isTouched(by mouse: CGPoint) -> Bool {
        guard let layout else { return false }
        let across = mouse.x - layout.notchCenterX - model.position
        return abs(across) < 22 && layout.screenFrame.maxY - mouse.y < layout.notchSize.height
    }

    func mouseMoved(to mouse: CGPoint) {
        guard let layout, !model.pose.isMoving else { return }
        let across = mouse.x - layout.notchCenterX - model.position
        let below = layout.screenFrame.maxY - mouse.y
        if isTouched(by: mouse) {
            startLife(in: layout, isScared: true)
            return
        }
        let isNear = abs(across) < 160 && below < 120
        if isNear, model.pose == .sleeping, abs(across) < 80 {
            startLife(in: layout, isScared: false)
        }
        let direction = isNear ? (across / 160 * 4).rounded() / 4 : nil
        if model.mouseDirection != direction {
            model.mouseDirection = direction
        }
    }

    private func startLife(in layout: IslandLayout, isScared: Bool) {
        lifeTask?.cancel()
        model.pose = .sitting
        lifeTask = Task { [weak self] in
            if isScared {
                await self?.move(in: layout, pose: .running)
            }
            while !Task.isCancelled {
                await self?.rest()
                await self?.move(in: layout, pose: .walking)
            }
        }
    }

    private func rest() async {
        await stay(.sitting, seconds: 5...12)
        switch Int.random(in: 0..<3) {
        case 0:
            await stay(.sleeping, seconds: 20...60)
            await stay(.sitting, seconds: 2...4)
        case 1:
            await stay(.busy, seconds: 3...5)
            await stay(.sitting, seconds: 3...6)
        default:
            break
        }
    }

    private func stay(_ pose: PetPose, seconds: ClosedRange<Double>) async {
        guard !Task.isCancelled else { return }
        model.pose = pose
        try? await Task.sleep(for: .seconds(.random(in: seconds)))
    }

    private func move(in layout: IslandLayout, pose: PetPose) async {
        guard !Task.isCancelled, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        let changesSide = pose == .running || Double.random(in: 0..<1) < 0.35
        let isGoingLeft = (model.position < 0) != changesSide
        let target = freeSpot(in: layout, side: isGoingLeft ? -1 : 1)
        await travel(to: target, pose: pose)
    }

    func travel(to target: Double, pose: PetPose) async {
        guard !Task.isCancelled else { return }
        let speed = pose == .running ? runningSpeed : walkingSpeed
        let isGoingLeft = target < model.position
        model.mouseDirection = nil
        model.isFacingLeft = isGoingLeft
        model.pose = pose
        if (target < 0) != (model.position < 0) {
            await passBehindIsland(toLeft: isGoingLeft, speed: speed)
        }
        await go(to: target, speed: speed)
        guard !Task.isCancelled else { return }
        model.pose = .sitting
    }

    private func passBehindIsland(toLeft isGoingLeft: Bool, speed: Double) async {
        let exit: Double = isGoingLeft ? -1 : 1
        let edge = islandWidth() / 2
        await go(to: -exit * (edge - hiddenDepth), speed: speed)
        await go(to: exit * (edge - hiddenDepth), speed: 400)
        await go(to: exit * (edge - peekDepth), speed: speed)
        guard !Task.isCancelled else { return }
        try? await Task.sleep(for: .seconds(speed == runningSpeed ? 0.3 : 1))
    }

    private func go(to target: Double, speed: Double) async {
        guard !Task.isCancelled else { return }
        let seconds = abs(target - model.position) / speed
        withAnimation(.linear(duration: seconds)) {
            model.position = target
        }
        try? await Task.sleep(for: .seconds(seconds))
    }

    private func freeSpot(in layout: IslandLayout, side: Double) -> Double {
        let spots = (0..<12).map { _ in side * spot(in: layout) }
        let taken = friends().filter { $0 !== self && $0.isActive }.map(\.model.position)
        let distance = { (spot: Double) in taken.map { abs(spot - $0) }.min() ?? .infinity }
        return spots.first { distance($0) > 40 } ?? spots.max { distance($0) < distance($1) } ?? spots[0]
    }

    private func spot(in layout: IslandLayout) -> Double {
        layout.notchSize.width / 2 + .random(in: PetsController.distanceFromNotch)
    }
}
