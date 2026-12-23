import SwiftUI

@main
struct NotchletApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("notchlet", systemImage: "capsule.fill") {
            Button("Settings...") {
                appDelegate.settings.show()
            }
            .keyboardShortcut(",")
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
    let settings = SettingsWindow()
    private var island: IslandController?
    private var pets: PetsController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let island = IslandController()
        island.start { [weak self] in self?.settings.show() }
        self.island = island
        let pets = PetsController()
        pets.start { [weak island] in island?.restingWidth ?? 0 }
        self.pets = pets
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        island?.moveToNotch()
        pets?.moveToNotch()
    }
}
