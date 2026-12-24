import ServiceManagement
import SwiftUI

struct LoginToggle: View {
    @State private var isOn: Bool = SMAppService.mainApp.status == .enabled

    var body: some View {
        Toggle("Open at login", isOn: Binding(get: { isOn }, set: { setOpenAtLogin($0) }))
            .onAppear { refresh() }
            .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                refresh()
            }
    }

    private func setOpenAtLogin(_ shouldOpen: Bool) {
        do {
            if shouldOpen {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Open at login failed:", error)
        }
        if shouldOpen, SMAppService.mainApp.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
        refresh()
    }

    private func refresh() {
        isOn = SMAppService.mainApp.status == .enabled
    }
}
