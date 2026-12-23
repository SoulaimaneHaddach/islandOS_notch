import Foundation

enum Friend: String, CaseIterable {
    case first
    case second

    var kindKey: String {
        "\(rawValue)FriendKind"
    }

    var colorKey: String {
        "\(rawValue)FriendColor"
    }

    var defaultKind: PetKind {
        self == .first ? .cat : .robot
    }

    var defaultColor: Int {
        self == .first ? 0xF5A34A : 0xD6E0F0
    }

    var kind: PetKind {
        UserDefaults.standard.string(forKey: kindKey).flatMap { PetKind(rawValue: $0) } ?? defaultKind
    }

    var color: Int {
        UserDefaults.standard.object(forKey: colorKey) as? Int ?? defaultColor
    }
}
