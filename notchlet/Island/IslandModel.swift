import AppKit
import Observation
import SwiftUI

@MainActor
@Observable
final class IslandModel {
    var state = IslandState.collapsed
    var collapsedSize = CGSize.zero
    var wideSize = CGSize.zero
    var musicSize = CGSize.zero
    var expandedSize = CGSize.zero
    var notchHeight: CGFloat = 0
    var battery: BatteryStatus?
    var focus: FocusSession?
    var focusWeek: [FocusDay] = []
    var isAwake = false
    var nextEvent: CalendarEvent?
    var month = CalendarMonth()
    var selectedDay = Calendar.current.startOfDay(for: .now)
    var calendarProblem: String?
    var song: Song?
    var cover: NSImage?
    var coverColor: Color?
    var isMirrorOpen = false
    var isCameraBlocked = false
    var files: [URL] = []
    var isDroppingFile = false
    var pages = [IslandPage.home]
    var page = IslandPage.home
    var pageOffset = 0.0
    var copied: [CopiedText] = []
    var isCopyBlocked = false
    var gitHub = GitHubState.off
    var songNeighbor = SongNeighbor.focus

    var size: CGSize {
        switch state {
        case .collapsed: collapsedSize
        case .charging, .focus, .focusDone, .breakDone, .eventSoon: wideSize
        case .music: musicSize
        case .expanded: expandedSize
        }
    }

    var showsGitHubAtHome: Bool {
        songNeighbor == .gitHub && gitHub != .off
    }

    var showsShelf: Bool {
        isDroppingFile || !files.isEmpty
    }

    var canJoinMeeting: Bool {
        nextEvent?.canJoin(at: .now) == true
    }
}
