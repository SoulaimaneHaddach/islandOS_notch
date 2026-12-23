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
    var songNeighbor = SongNeighbor.tools

    var isGitHubNextToSong: Bool {
        guard songNeighbor == .gitHub, case .ready = gitHub else { return false }
        let isMeetingSoon = nextEvent?.link != nil && nextEvent?.isSoon(at: .now) == true
        return song != nil && !isMirrorOpen && !isMeetingSoon
    }
}
