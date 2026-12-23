import AppKit
import SwiftUI

@MainActor
final class IslandController {
    private let model = IslandModel()
    private let panel = IslandPanel()
    private var layout: IslandLayout?
    private var mouseMonitors: [Any] = []
    private var batteryMonitor: BatteryMonitor?
    private var chargingTask: Task<Void, Never>?

    func start() {
        let hostingView = NSHostingView(rootView: IslandView(model: model))
        hostingView.sizingOptions = []
        hostingView.safeAreaRegions = []
        panel.contentView = hostingView
        moveToNotch()
        watchMouse()
        watchBattery()
    }

    func moveToNotch() {
        guard let screen = NSScreen.forIsland else {
            layout = nil
            panel.orderOut(nil)
            return
        }
        let newLayout = IslandLayout(screen: screen)
        layout = newLayout
        model.collapsedSize = newLayout.collapsedSize
        model.chargingSize = newLayout.chargingSize
        model.expandedSize = newLayout.expandedSize
        model.notchHeight = newLayout.notchSize.height
        panel.setFrame(newLayout.windowFrame, display: true)
        panel.orderFrontRegardless()
        updateHover()
    }

    private func watchMouse() {
        let global = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in
            self?.updateHover()
        }
        let local = NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            self?.updateHover()
            return event
        }
        mouseMonitors = [global, local].compactMap { $0 }
    }

    private func watchBattery() {
        let monitor = BatteryMonitor { [weak self] status in
            self?.updateBattery(status)
        }
        monitor.start()
        batteryMonitor = monitor
    }

    private func updateBattery(_ status: BatteryStatus?) {
        let wasUnplugged = model.battery?.isPluggedIn == false
        model.battery = status
        if wasUnplugged, status?.isPluggedIn == true {
            showCharging()
        }
    }

    private func showCharging() {
        guard model.state == .collapsed else { return }
        setState(.charging)
        chargingTask?.cancel()
        chargingTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, self?.model.state == .charging else { return }
            self?.setState(.collapsed)
        }
    }

    private func updateHover() {
        guard let layout else { return }
        if layout.isMouseOnIsland(NSEvent.mouseLocation, state: model.state) {
            setState(.expanded)
        } else if model.state == .expanded {
            setState(.collapsed)
        }
    }

    private func setState(_ state: IslandState) {
        guard state != model.state else { return }
        model.state = state
        panel.ignoresMouseEvents = state != .expanded
    }
}
