import SwiftUI

enum PetSetting {
    static let key = "showsSleepyCat"

    static var isOn: Bool {
        UserDefaults.standard.object(forKey: key) as? Bool ?? true
    }
}

struct PetToggle: View {
    @AppStorage(PetSetting.key) private var isOn = true

    var body: some View {
        Toggle("Cat and robot", isOn: $isOn)
    }
}
