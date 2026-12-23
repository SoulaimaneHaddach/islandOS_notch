import SwiftUI

@main
struct NotchletApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("notchlet", systemImage: "capsule.fill") {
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
        listenForLinks()
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        island?.moveToNotch()
    }

    private func listenForLinks() {
        NSAppleEventManager.shared().setEventHandler(
            self,
            andSelector: #selector(openLink(_:reply:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
    }

    @objc private func openLink(_ event: NSAppleEventDescriptor, reply: NSAppleEventDescriptor) {
        guard let link = event.paramDescriptor(forKeyword: AEKeyword(keyDirectObject))?.stringValue,
              let url = URL(string: link),
              let message = IslandMessage(url: url) else { return }
        island?.show(message)
    }
}
