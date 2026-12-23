import AppKit
import Observation

@MainActor
@Observable
final class IslandModel {
    var state = IslandState.collapsed
    var collapsedSize = CGSize.zero
    var wideSize = CGSize.zero
    var songSize = CGSize.zero
    var musicSize = CGSize.zero
    var expandedSize = CGSize.zero
    var notchHeight: CGFloat = 0
    var battery: BatteryStatus?
    var focus: FocusSession?
    var hasCalendarAccess = false
    var nextEvent: CalendarEvent?
    var song: Song?
    var cover: NSImage?
}
