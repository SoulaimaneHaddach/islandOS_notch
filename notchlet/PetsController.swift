import AppKit
import SwiftUI

@MainActor
final class PetsController {
    static let distanceFromNotch = 80.0...170.0
    private let cat = Pet(kind: .cat, walkingSpeed: 28, runningSpeed: 110, startSide: -1)
    private let robot = Pet(kind: .robot, walkingSpeed: 22, runningSpeed: 85, startSide: 1)
    private let panel = PetPanel()
    private var layout: IslandLayout?
    private var isShowing = false
    private var mouseMonitor: Any?
    private var settingTask: Task<Void, Never>?

    func start(islandWidth: @escaping () -> Double) {
        cat.friend = robot
        robot.friend = cat
        cat.islandWidth = islandWidth
        robot.islandWidth = islandWidth
        let hostingView = NSHostingView(rootView: PetStage(pets: [robot.model, cat.model]))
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
        guard let layout, PetSetting.isOn else {
            hide()
            return
        }
        guard !isShowing else { return }
        isShowing = true
        panel.orderFrontRegardless()
        cat.start(in: layout)
        robot.start(in: layout)
    }

    private func hide() {
        isShowing = false
        cat.stop()
        robot.stop()
        panel.orderOut(nil)
    }

    private func mouseMoved() {
        guard isShowing else { return }
        cat.mouseMoved(to: NSEvent.mouseLocation)
        robot.mouseMoved(to: NSEvent.mouseLocation)
    }
}
