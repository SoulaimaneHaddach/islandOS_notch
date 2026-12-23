enum PetPose {
    case sitting
    case walking
    case running
    case sleeping
    case busy

    var isMoving: Bool {
        self == .walking || self == .running
    }

    var frameTime: Double {
        self == .running ? 1.0 / 24 : 1.0 / 15
    }
}
