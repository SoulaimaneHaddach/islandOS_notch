import Foundation

enum Setting: String, CaseIterable {
    case music = "showsMusic"
    case events = "showsEvents"
    case charging = "showsCharging"
    case fileShelf = "showsFileShelf"
    case mirror = "showsMirror"
    case keepAwake = "showsKeepAwake"
    case hoverFeel = "playsHoverFeel"
    case orangeCat = "showsSleepyCat"
    case whiteCat = "showsWhiteCat"
    case robot = "showsRobot"

    var isOn: Bool {
        UserDefaults.standard.object(forKey: rawValue) as? Bool ?? true
    }
}

enum FocusLength: String, CaseIterable {
    case short = "shortFocusMinutes"
    case medium = "mediumFocusMinutes"
    case long = "longFocusMinutes"

    var defaultMinutes: Int {
        switch self {
        case .short: 15
        case .medium: 25
        case .long: 50
        }
    }
}
