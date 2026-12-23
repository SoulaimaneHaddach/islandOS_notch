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
    var isAwake = false
    var nextEvent: CalendarEvent?
    var song: Song?
    var cover: NSImage?
    var coverColor: Color?
    var isMirrorOpen = false
    var isCameraBlocked = false
    var catLook: Double?
    var files: [URL] = []
    var isDroppingFile = false
}
