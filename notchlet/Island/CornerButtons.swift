import SwiftUI

struct CornerButtons: View {
    @AppStorage(Setting.mirror.rawValue) private var showsMirror = true
    @AppStorage(Setting.keepAwake.rawValue) private var showsAwake = true
    let isAwake: Bool
    let isMirrorOpen: Bool
    let toggleAwake: () -> Void
    let toggleMirror: () -> Void
    let openSettings: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            if showsAwake {
                CornerButton(
                    icon: isAwake ? "cup.and.saucer.fill" : "cup.and.saucer",
                    label: isAwake ? "Let the Mac sleep" : "Keep the Mac awake",
                    isOn: isAwake,
                    action: toggleAwake
                )
            }
            if showsMirror {
                CornerButton(
                    icon: isMirrorOpen ? "person.crop.square.fill" : "person.crop.square",
                    label: isMirrorOpen ? "Close the mirror" : "Open the mirror",
                    isOn: isMirrorOpen,
                    action: toggleMirror
                )
            }
            CornerButton(icon: "gearshape.fill", label: "Open settings", turns: true, action: openSettings)
        }
    }
}
