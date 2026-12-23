import SwiftUI

@main
struct NotchletApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("notchlet", systemImage: "capsule.fill") {
            CatToggle()
            LoginToggle()
            Divider()
            Button("Quit notchlet") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var island: IslandController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let island = IslandController()
        island.start()
        self.island = island
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        island?.moveToNotch()
    }
}
