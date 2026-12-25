import Foundation

enum Setting: String, CaseIterable {
    case music = "showsMusic"
    case events = "showsEvents"
    case charging = "showsCharging"
    case fileShelf = "showsFileShelf"
    case copied = "keepsCopied"
    case mirror = "showsMirror"
    case keepAwake = "showsKeepAwake"
    case lockScreenLock = "showsLockScreenLock"
    case lockScreenMusic = "showsLockScreenMusic"
    case hoverFeel = "playsHoverFeel"
    case reactions = "friendsReact"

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
