import Observation

@MainActor
@Observable
final class CatModel {
    var position = 0.0
    var isWalking = false
    var isFacingLeft = false
}
