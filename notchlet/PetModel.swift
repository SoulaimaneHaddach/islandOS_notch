import Observation

enum PetKind {
    case cat
    case robot
}

@MainActor
@Observable
final class PetModel {
    let kind: PetKind
    var position = 0.0
    var pose = PetPose.sitting
    var mouseDirection: Double?
    var isFacingLeft = false
    var jumpHeight = 0.0

    init(kind: PetKind) {
        self.kind = kind
    }
}
