# notchlet

A Dynamic Island for the MacBook notch, built in Swift.

notchlet turns the notch into a small live space for quick info and controls, inspired by the Dynamic Island on iPhone. Move your mouse over the notch and the island grows. Move away and it shrinks back.

## Requirements

- macOS 14 or later
- Xcode 16 or later, to build it

A MacBook with a notch is best. On other Macs, the island appears at the top centre of the main screen.

## Run it

```bash
git clone https://github.com/SoulaimaneHaddach/islandOS_notch.git
cd islandOS_notch
open -a Xcode notchlet.xcodeproj
```

Press **⌘R** in Xcode, then move your mouse onto the notch.

notchlet has no Dock icon. To quit, click the capsule icon in the menu bar and choose **Quit notchlet**.

## How it works

| File | Role |
| --- | --- |
| `NotchletApp.swift` | Starts the app and adds the menu bar icon |
| `IslandController.swift` | Places the window and watches the mouse |
| `IslandPanel.swift` | Transparent window above the menu bar |
| `IslandLayout.swift` | Calculates sizes and positions |
| `IslandLayout+Screen.swift` | Finds the notch on the screen |
| `IslandModel.swift` | Holds the island's state |
| `IslandView.swift` | Draws and animates the island |

Built with Swift, SwiftUI and AppKit, with no third-party libraries.

## Privacy

notchlet collects no data. It runs in the macOS App Sandbox without network permission, so it can't connect to the internet. It reads the mouse position only to know when to expand.
