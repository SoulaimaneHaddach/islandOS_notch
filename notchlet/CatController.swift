import AppKit
import SwiftUI

@MainActor
final class CatController {
    private let walkingSpeed = 28.0
    private let runningSpeed = 110.0
    private let distanceFromNotch = 80.0...170.0
    private let model = CatModel()
    private let panel = CatPanel()
    private var layout: IslandLayout?
    private var mouseMonitor: Any?
    private var lifeTask: Task<Void, Never>?
    private var settingTask: Task<Void, Never>?

    func start() {
        let hostingView = NSHostingView(rootView: CatStage(model: model))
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
        lifeTask?.cancel()
        lifeTask = nil
        if let screen = NSScreen.forIsland {
            let layout = IslandLayout(screen: screen)
            self.layout = layout
            let width = layout.notchSize.width + (distanceFromNotch.upperBound + 30) * 2
            panel.setFrame(CGRect(
                x: layout.notchCenterX - width / 2,
                y: layout.screenFrame.maxY - layout.notchSize.height,
                width: width,
                height: layout.notchSize.height
            ), display: true)
        } else {
            layout = nil
        }
        update()
    }

    private func update() {
        guard let layout, CatSetting.isOn else {
            lifeTask?.cancel()
            lifeTask = nil
            panel.orderOut(nil)
            return
        }
        guard lifeTask == nil else { return }
        model.position = -spot(in: layout)
        panel.orderFrontRegardless()
        startLife(in: layout, isScared: false)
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
            await stay(.licking, seconds: 3...5)
            await stay(.sitting, seconds: 3...6)
        default:
            break
        }
    }

    private func stay(_ pose: CatPose, seconds: ClosedRange<Double>) async {
        guard !Task.isCancelled else { return }
        model.pose = pose
        try? await Task.sleep(for: .seconds(.random(in: seconds)))
    }

    private func move(in layout: IslandLayout, pose: CatPose) async {
        guard !Task.isCancelled, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        let changesSide = pose == .running || Double.random(in: 0..<1) < 0.35
        let isGoingLeft = (model.position < 0) != changesSide
        let target = isGoingLeft ? -spot(in: layout) : spot(in: layout)
        let seconds = abs(target - model.position) / (pose == .running ? runningSpeed : walkingSpeed)
        model.mouseDirection = nil
        model.isFacingLeft = target < model.position
        model.pose = pose
        withAnimation(.linear(duration: seconds)) {
            model.position = target
        }
        try? await Task.sleep(for: .seconds(seconds))
        guard !Task.isCancelled else { return }
        model.pose = .sitting
    }

    private func spot(in layout: IslandLayout) -> Double {
        layout.notchSize.width / 2 + .random(in: distanceFromNotch)
    }

    private func mouseMoved() {
        guard let layout, lifeTask != nil, !model.pose.isMoving else { return }
        let mouse = NSEvent.mouseLocation
        let across = mouse.x - layout.notchCenterX - model.position
        let below = layout.screenFrame.maxY - mouse.y
        if abs(across) < 22, below < layout.notchSize.height {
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
}
