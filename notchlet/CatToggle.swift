import SwiftUI

enum CatSetting {
    static let key = "showsSleepyCat"

    static var isOn: Bool {
        UserDefaults.standard.object(forKey: key) as? Bool ?? true
    }
}

struct CatToggle: View {
    @AppStorage(CatSetting.key) private var isOn = true

    var body: some View {
        Toggle("Sleepy cat", isOn: $isOn)
    }
}
