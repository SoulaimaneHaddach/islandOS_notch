<img src="notchlet/Assets.xcassets/AppIcon.appiconset/icon_256.png" width="128" alt="notchlet icon">

# notchlet

A Dynamic Island for the MacBook notch, built in Swift. It comes with two little friends in your menu bar.

notchlet turns the notch into a small live space for music, a focus timer, files and more, inspired by the Dynamic Island on iPhone. Move your mouse over the notch and the island grows. Move away and it shrinks back.

![Animated demo of notchlet: the island opens to show the song, the focus timer, copied things, GitHub squares, the calendar, the mirror and the file shelf, and two friends dance next to it](docs/demo.gif)

*An animated demo, not a screen recording.*

## Features

**In the island**

- **Music** from Spotify and Apple Music, with the album cover, a progress bar, and play, pause and skip buttons. The colors follow the album cover.
- **Focus timer** with the countdown next to the notch. The default times are 15, 25 and 50 minutes, and you can change them. A 5 minute break starts after each session, and you can change it or turn it off. Under the timer you see your sessions today and in the last 7 days.
- **GitHub squares:** type your GitHub username in the settings to see your green squares and how many days in a row you were active. Choose in the settings if the focus timer or the squares show next to the song. The other one gets its own page.
- **Calendar:** a page with the whole month, with small dots in the colors of your calendars. Click a day to see its events. The notch shows a countdown in the 10 minutes before an event, with a Join button for Zoom, Google Meet, Teams, Webex and FaceTime links.
- **File shelf:** drag files onto the notch, then drag them out into another app. Your original files stay where they are.
- **Copied things:** swipe left on the island with two fingers to see the last 20 texts you copied. Click one to copy it again.
- **Mirror** to check your camera before a call.
- **Keep awake** button that stops the Mac from going to sleep.
- **Lock screen:** a small lock next to the notch while your Mac is locked, and a music card with your song and its buttons, like on iPhone. Apple has no official way to do this, so a macOS update can break it. Anyone near your Mac can see the song, so you can turn the lock and the music card on or off separately in the settings. There you can also choose how dark or glassy the card is.
- **Charging** animation with the battery level when you plug in the charger.

**In the menu bar**

- **Two friends** live next to the notch. Each one can be a cat or a robot, in any color you like. They walk, sleep, look at your mouse, play ball and chase each other. They dance when a song plays, put on glasses and sit still during a focus session, and get tired when the battery is low. Click one to pet it, but come slowly: a fast mouse scares them away. You can also keep just one, or none.

**Settings**

- Turn off anything you don't want.
- Open notchlet at login, off by default.

notchlet also follows the Reduce Motion accessibility setting. In Low Power Mode, your friends stay where they are to save battery, and only run if a fast mouse scares them.

## Download

1. Download `notchlet.zip` from the [latest release](https://github.com/SoulaimaneHaddach/islandOS_notch/releases/latest) and open it.
2. Move notchlet to your Applications folder and open it.
3. macOS blocks it the first time, because the app is not checked by Apple. Go to **System Settings > Privacy & Security**, scroll down and click **Open Anyway**.

You need macOS 14 or later. You don't need Xcode.

## Requirements

- macOS 14 or later
- Xcode 16.3 or later, to build it

A MacBook with a notch is best. On other Macs, the island appears at the top centre of the main screen.

## Run it

```bash
git clone https://github.com/SoulaimaneHaddach/islandOS_notch.git
cd islandOS_notch
open -a Xcode notchlet.xcodeproj
```

Press **⌘R** in Xcode, then move your mouse onto the notch.

To use it every day without Xcode, put it in your Applications folder:

```bash
./install.sh
```

Run the same command again after you change the code or pull a new version.

notchlet has no Dock icon. Click the gear inside the island to open the settings, or the capsule icon in the menu bar to open them or to quit.

### Permissions

macOS asks for each permission when notchlet first needs it. If you say no, everything else still works.

| Permission | Used for |
| --- | --- |
| Calendar | Showing your events |
| Control Spotify or Music | The song's cover and time, and the play, pause and skip buttons |
| Camera | The mirror |
| Paste from Other Apps | The list of copied things, on newer versions of macOS |

## Privacy

notchlet collects no data and runs in the macOS App Sandbox.

- **Internet:** used only to download the album cover of the song playing in Spotify, from Spotify's image servers, and your GitHub squares from github.com if you typed a username. Nothing downloaded is saved.
- **Camera:** on only while the mirror is open. Nothing is recorded, saved or sent.
- **Calendar:** never changed, saved or sent anywhere. A meeting link opens only when you click Join.
- **Files:** the shelf only remembers where your files are, and forgets them when you quit.
- **Copied things:** kept only in memory and never sent anywhere. The list is gone when you quit. It shows every text you copy, passwords too, so turn it off in the settings if you share your screen. That also empties the list.
- **Focus history:** only the number of sessions you finish each day, saved on your Mac.
- **Mouse position:** used only to open the island and to let your friends see your mouse. It is not saved.

## How it works

The project has no third-party libraries. It uses SwiftUI to draw, and AppKit for the windows above the menu bar. The code is in `notchlet/`, with one folder for each part of the app.

| Folder | Files | Role |
| --- | --- | --- |
| **App** | `NotchletApp` | Starts the app and shows the menu bar menu |
| **Island** | `IslandController` | Connects everything and decides what the island shows |
| | `IslandState`, `IslandModel` | Hold what the island is showing now |
| | `IslandLayout` | Finds the notch and calculates sizes |
| | `IslandView`, `IslandShape`, `IslandPanel` | Draw the island, and the transparent window it lives in |
| | `IslandPage`, `PageButtons`, `SwipeMonitor` | The pages of the island and the swipe between them |
| | `CornerButton`, `CornerButtons` | The keep awake, mirror and settings buttons |
| **Music** | `MusicMonitor`, `MusicRemote`, `Song` | Know what is playing and control it |
| | `SongPanel`, `SongProgress`, `MusicControls` | The music part of the open island |
| | `AlbumColor`, `VividColor` | Find the strongest color in the album cover |
| **Focus** | `FocusSession`, `FocusControls`, `BreakStepper` | The focus timer and the breaks |
| | `FocusHistory`, `FocusPage` | Count your sessions and show the last 7 days |
| **Calendar** | `CalendarMonitor` | Reads the calendar from macOS |
| | `CalendarMonth`, `CalendarPage`, `MonthGrid`, `EventCard` | The calendar page |
| | `MeetingLink` | Find the meeting link in an event |
| **GitHub** | `GitHubMonitor`, `GitHubYear`, `GitHubView`, `GitHubSettings` | Read and show your public GitHub squares |
| **Friends** | `Friend`, `Pet`, `PetGames`, `PetMood`, `PetsController` | How your friends move, rest, play and react |
| | `CatBody`, `PetBubble`, `PetColors`, `RobotBody`, `Ball` | Drawings made in code, with no image files |
| **Tools** | `FileDragMonitor`, `FileDropView`, `FileShelf` | Catch files and keep them on the shelf |
| | `CopyMonitor`, `CopiedText`, `CopiedPage` | Remember and show the texts you copied |
| | `MirrorCamera`, `MirrorView` | The camera mirror |
| | `KeepAwake` | Stops the Mac from going to sleep |
| | `BatteryMonitor` | Reads the battery from macOS |
| **Lock screen** | `LockScreenController` | Knows when the Mac is locked, and shows the lock and the music card |
| | `LockScreenView`, `LockScreenMusic`, `DarkGlass` | Draw the small lock and the music card |
| | `LockScreenPanel`, `LockScreenSpace` | The windows above the lock screen |
| | `LockScreenSettings` | The on/off switches and the glass slider |
| **Settings** | `Setting`, `SettingsView`, `SettingsWindow` | The settings |

## License

[MIT](LICENSE)
