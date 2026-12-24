import Observation

enum PetKind: String {
    case cat
    case robot
    case nobody

    var walkingSpeed: Double {
        self == .cat ? 28 : 22
    }

    var runningSpeed: Double {
        self == .cat ? 110 : 85
    }
}

@MainActor
@Observable
final class PetModel {
    let friend: Friend
    var kind = PetKind.nobody
    var color: Int
    var position = 0.0
    var pose = PetPose.sitting
    var mouseDirection: Double?
    var isFacingLeft = false
    var jumpHeight = 0.0

    init(friend: Friend) {
        self.friend = friend
        color = friend.color
    }
}
