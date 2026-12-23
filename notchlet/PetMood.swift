enum PetMood {
    case normal
    case dancing
    case focusing
    case tired

    init(isFocusing: Bool, battery: BatteryStatus?, isMusicPlaying: Bool) {
        if isFocusing {
            self = .focusing
        } else if let battery, battery.percent <= 20, !battery.isPluggedIn {
            self = .tired
        } else {
            self = isMusicPlaying ? .dancing : .normal
        }
    }

    var isActive: Bool {
        self == .normal || self == .dancing
    }
}
