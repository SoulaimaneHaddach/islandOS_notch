enum CatPose {
    case sitting
    case walking
    case running
    case sleeping
    case licking

    var isMoving: Bool {
        self == .walking || self == .running
    }
}
