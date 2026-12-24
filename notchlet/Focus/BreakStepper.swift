import SwiftUI

enum BreakLength {
    static let key = "breakMinutes"
    static let defaultMinutes = 5

    static var minutes: Int {
        UserDefaults.standard.object(forKey: key) as? Int ?? defaultMinutes
    }
}

struct BreakStepper: View {
    @AppStorage(BreakLength.key) private var minutes = BreakLength.defaultMinutes

    var body: some View {
        Stepper(value: $minutes, in: 0...30, step: 5) {
            LabeledContent("Break after focus", value: minutes == 0 ? "Off" : "\(minutes) min")
        }
    }
}
