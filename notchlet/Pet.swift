import AppKit
import SwiftUI

@MainActor
final class Pet {
    private enum Feeling {
        case calm
        case scared
        case happy
    }

    let model: PetModel
    weak var friend: Pet?
    var islandWidth: () -> Double = { 0 }
    private var mood = PetMood.normal
    private var isMouseOver = false
    private let hiddenDepth = 24.0
    private var layout: IslandLayout?
    private var lifeTask: Task<Void, Never>?

    static var isSavingPower: Bool {
        ProcessInfo.processInfo.isLowPowerModeEnabled || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    }

    var isActive: Bool {
        layout != nil
    }

    init(friend: Friend) {
        model = PetModel(friend: friend)
    }

    func start(in layout: IslandLayout) {
        let isLeft = model.friend == .first
        model.position = freeSpot(in: layout, side: isLeft ? -1 : 1)
        self.layout = layout
        model.isFacingLeft = !isLeft
        startLife(in: layout, feeling: .calm)
    }

    func stop() {
        lifeTask?.cancel()
        model.pose = .sitting
        layout = nil
    }

    func setMood(_ mood: PetMood, isPlaying: Bool) {
        self.mood = mood
        guard let layout, !isPlaying, !model.pose.isMoving else { return }
        startLife(in: layout, feeling: .calm)
    }

    func beginPlay() {
        lifeTask?.cancel()
        model.pose = .sitting
        model.mouseDirection = nil
    }

    func endPlay() {
        guard let layout else { return }
        startLife(in: layout, feeling: .calm)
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

    func cuddle() {
        guard let layout, !model.pose.isMoving else { return }
        startLife(in: layout, feeling: .happy)
    }

    func mouseMoved(to mouse: CGPoint, isFast: Bool) {
        guard let layout, !model.pose.isMoving else { return }
        let across = mouse.x - layout.notchCenterX - model.position
        let below = layout.screenFrame.maxY - mouse.y
        let wasMouseOver = isMouseOver
        isMouseOver = isTouched(by: mouse)
        if isFast, isMouseOver, !wasMouseOver {
            startLife(in: layout, feeling: .scared)
            return
        }
        let isNear = abs(across) < 160 && below < 120
        if isNear, model.pose == .sleeping, abs(across) < 80 {
            startLife(in: layout, feeling: .calm)
        }
        let direction = isNear ? (across / 160 * 4).rounded() / 4 : nil
        if model.mouseDirection != direction {
            model.mouseDirection = direction
        }
    }

    private func startLife(in layout: IslandLayout, feeling: Feeling) {
        lifeTask?.cancel()
        model.pose = .sitting
        let isBehindIsland = abs(model.position) < islandWidth() / 2
        lifeTask = Task { [weak self] in
            if feeling == .scared || isBehindIsland {
                await self?.move(in: layout, pose: .running)
            }
            if feeling == .happy {
                await self?.stay(.happy, seconds: 2.5...3.5)
            }
            while !Task.isCancelled {
                await self?.rest()
                await self?.move(in: layout, pose: .walking)
            }
        }
    }

    private func rest() async {
        switch mood {
        case .normal:
            await relax()
        case .dancing:
            if !Self.isSavingPower {
                await stay(.dancing, seconds: 6...10)
            }
            await stay(.sitting, seconds: 15...30)
        case .focusing:
            await stay(.focusing, seconds: 60...120)
        case .tired:
            await stay(.tired, seconds: 15...30)
            await stay(.sleeping, seconds: 60...180)
        }
    }

    private func relax() async {
        await stay(.sitting, seconds: 12...30)
        switch Int.random(in: 0..<3) {
        case 0:
            await stay(.sleeping, seconds: 40...120)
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
        guard pose == .running || (mood.isActive && !Self.isSavingPower) else { return }
        let changesSide = pose == .running || Double.random(in: 0..<1) < 0.35
        let isGoingLeft = (model.position < 0) != changesSide
        let target = freeSpot(in: layout, side: isGoingLeft ? -1 : 1)
        await travel(to: target, pose: pose)
    }

    func travel(to target: Double, pose: PetPose) async {
        guard !Task.isCancelled else { return }
        let speed = pose == .running ? model.kind.runningSpeed : model.kind.walkingSpeed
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
        guard let friend, friend.isActive else { return spots[0] }
        let distance = { (spot: Double) in abs(spot - friend.model.position) }
        return spots.first { distance($0) > 40 } ?? spots.max { distance($0) < distance($1) } ?? spots[0]
    }

    private func spot(in layout: IslandLayout) -> Double {
        layout.notchSize.width / 2 + .random(in: PetsController.distanceFromNotch)
    }
}
