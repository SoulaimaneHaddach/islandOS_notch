import Observation

enum PetKind {
    case orangeCat
    case whiteCat
    case robot

    var setting: Setting {
        switch self {
        case .orangeCat: .orangeCat
        case .whiteCat: .whiteCat
        case .robot: .robot
        }
    }
}

@MainActor
@Observable
final class PetModel {
    let kind: PetKind
    var isVisible = false
    var position = 0.0
    var pose = PetPose.sitting
    var mouseDirection: Double?
    var isFacingLeft = false
    var jumpHeight = 0.0

    init(kind: PetKind) {
        self.kind = kind
    }
}
