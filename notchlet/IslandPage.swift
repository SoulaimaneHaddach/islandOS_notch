import Foundation

enum IslandPage {
    case home
    case copied
    case focus
    case calendar
    case gitHub

    var name: String {
        switch self {
        case .home: "Home"
        case .copied: "Copied things"
        case .focus: "Focus"
        case .calendar: "Calendar"
        case .gitHub: "GitHub"
        }
    }

    var icon: String {
        switch self {
        case .home: "house.fill"
        case .copied: "doc.on.clipboard.fill"
        case .focus: "timer"
        case .calendar: "calendar"
        case .gitHub: "square.grid.3x3.fill"
        }
    }
}
