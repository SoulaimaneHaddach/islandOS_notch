import Observation

@MainActor
@Observable
final class CatModel {
    var position = 0.0
    var pose = CatPose.sitting
    var mouseDirection: Double?
    var isFacingLeft = false
}
