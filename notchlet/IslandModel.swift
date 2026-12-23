import Foundation
import Observation

@MainActor
@Observable
final class IslandModel {
    var isExpanded = false
    var collapsedSize = CGSize.zero
    var expandedSize = CGSize.zero
    var notchHeight: CGFloat = 0
    var battery: BatteryStatus?
}
