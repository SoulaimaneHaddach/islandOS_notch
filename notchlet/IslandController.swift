import AppKit
import SwiftUI

@MainActor
final class IslandController {
    private let model = IslandModel()
    private let panel = IslandPanel()
    private var layout: IslandLayout?
    private var mouseMonitors: [Any] = []
    private var batteryMonitor: BatteryMonitor?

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
            self?.model.battery = status
        }
        monitor.start()
        batteryMonitor = monitor
    }

    private func updateHover() {
        guard let layout else { return }
        let shouldExpand = layout.isMouseOnIsland(NSEvent.mouseLocation, isExpanded: model.isExpanded)
        guard shouldExpand != model.isExpanded else { return }
        model.isExpanded = shouldExpand
        panel.ignoresMouseEvents = !shouldExpand
    }
}
