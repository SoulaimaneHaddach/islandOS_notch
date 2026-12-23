import AppKit
import SwiftUI

@MainActor
final class CatController {
    private let pointsPerSecond = 28.0
    private let distanceFromNotch = 80.0...170.0
    private let secondsOfRest = 10.0...30.0
    private let model = CatModel()
    private let panel = CatPanel()
    private var notchWidth: Double?
    private var lifeTask: Task<Void, Never>?
    private var settingTask: Task<Void, Never>?

    func start() {
        let hostingView = NSHostingView(rootView: CatStage(model: model))
        hostingView.sizingOptions = []
        hostingView.safeAreaRegions = []
        panel.contentView = hostingView
        moveToNotch()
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
            let width = layout.notchSize.width + (distanceFromNotch.upperBound + 30) * 2
            notchWidth = layout.notchSize.width
            panel.setFrame(CGRect(
                x: layout.notchCenterX - width / 2,
                y: layout.screenFrame.maxY - layout.notchSize.height,
                width: width,
                height: layout.notchSize.height
            ), display: true)
        } else {
            notchWidth = nil
        }
        update()
    }

    private func update() {
        guard let notchWidth, CatSetting.isOn else {
            lifeTask?.cancel()
            lifeTask = nil
            panel.orderOut(nil)
            return
        }
        guard lifeTask == nil else { return }
        model.isWalking = false
        model.position = -spot(notchWidth: notchWidth)
        panel.orderFrontRegardless()
        lifeTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.rest()
                await self?.walk(notchWidth: notchWidth)
            }
        }
    }

    private func spot(notchWidth: Double) -> Double {
        notchWidth / 2 + .random(in: distanceFromNotch)
    }

    private func rest() async {
        try? await Task.sleep(for: .seconds(.random(in: secondsOfRest)))
    }

    private func walk(notchWidth: Double) async {
        guard !Task.isCancelled, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        let side = Double.random(in: 0..<1) < 0.35 ? -model.position.sign.value : model.position.sign.value
        let target = side * spot(notchWidth: notchWidth)
        let seconds = abs(target - model.position) / pointsPerSecond
        model.isFacingLeft = target < model.position
        model.isWalking = true
        withAnimation(.linear(duration: seconds)) {
            model.position = target
        }
        try? await Task.sleep(for: .seconds(seconds))
        guard !Task.isCancelled else { return }
        model.isWalking = false
    }
}

private extension FloatingPointSign {
    var value: Double {
        self == .minus ? -1 : 1
    }
}
