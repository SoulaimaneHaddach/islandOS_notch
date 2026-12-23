enum PetPose {
    case sitting
    case walking
    case running
    case sleeping
    case busy

    var isMoving: Bool {
        self == .walking || self == .running
    }
}
