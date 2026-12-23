# notchlet

A Dynamic Island for the MacBook notch, built in Swift.

notchlet turns the notch into a small live space for quick info and controls, inspired by the Dynamic Island on iPhone. Move your mouse over the notch and the island grows. Move away and it shrinks back.

## Features

- **Clock and date** when you hover over the notch
- **Battery** level, with a short animation when you plug in the charger
- **Focus timer** for 15, 25 or 50 minutes, with the countdown next to the notch
- **Next calendar event**, with a countdown in the 10 minutes before it starts
- **Trackpad click** you can feel when the island opens
- **Open at login**, off by default
- Supports the Reduce Motion accessibility setting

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

notchlet has no Dock icon. Click the capsule icon in the menu bar to turn on **Open at login** or to quit.

The first time you run it, macOS asks for calendar access. If you say no, everything else still works.

## How it works

| Files | Role |
| --- | --- |
| `NotchletApp`, `LoginToggle` | Start the app and show the menu bar menu |
| `IslandController` | Connects everything and decides what the island shows |
| `IslandState`, `IslandModel` | Hold what the island is showing now |
| `IslandLayout` | Finds the notch and calculates sizes |
| `IslandPanel`, `IslandHostingView` | Transparent window above the menu bar |
| `IslandView` | Draws and animates the island |
| `ClockView`, `BatteryView`, `FocusControls`, `EventRow` | The parts inside the open island |
| `BatteryMonitor`, `CalendarMonitor` | Read the battery and the calendar from macOS |
| `FocusSession`, `CountdownText` | The focus timer |
| `HoverFeel` | Trackpad click and short cursor stop |

Built with Swift, SwiftUI and AppKit, with no third-party libraries.

## Privacy

notchlet collects no data. It runs in the macOS App Sandbox without network permission, so it can't connect to the internet.

- **Calendar:** used only to show your next event. It is never changed, saved or sent anywhere.
- **Mouse position:** used only to know when to open the island.
