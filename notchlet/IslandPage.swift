import Foundation

enum IslandPage {
    case home
    case copied

    var name: String {
        switch self {
        case .home: "Home"
        case .copied: "Copied things"
        }
    }

    var icon: String {
        switch self {
        case .home: "house.fill"
        case .copied: "doc.on.clipboard.fill"
        }
    }
}
