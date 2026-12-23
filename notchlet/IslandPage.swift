import Foundation

enum IslandPage {
    case home
    case copied
    case focus

    var name: String {
        switch self {
        case .home: "Home"
        case .copied: "Copied things"
        case .focus: "Focus history"
        }
    }

    var icon: String {
        switch self {
        case .home: "house.fill"
        case .copied: "doc.on.clipboard.fill"
        case .focus: "chart.bar.fill"
        }
    }
}
