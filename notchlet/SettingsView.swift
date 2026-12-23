import SwiftUI

struct SettingsView: View {
    var body: some View {
        Form {
            Section("Island") {
                SettingToggle("Music", setting: .music)
                SettingToggle("Calendar events", setting: .events)
                SettingToggle("Charging", setting: .charging)
                SettingToggle("File shelf", setting: .fileShelf)
                SettingToggle("Mirror button", setting: .mirror)
                SettingToggle("Keep awake button", setting: .keepAwake)
            }
            Section("Focus timer") {
                FocusLengthStepper("First button", length: .short)
                FocusLengthStepper("Second button", length: .medium)
                FocusLengthStepper("Third button", length: .long)
            }
            Section("Menu bar") {
                SettingToggle("Cat and robot", setting: .pets)
            }
            Section("General") {
                SettingToggle("Click feel when the island opens", setting: .hoverFeel)
                LoginToggle()
            }
        }
        .formStyle(.grouped)
        .frame(width: 400, height: 620)
    }
}

struct SettingToggle: View {
    private let title: String
    @AppStorage private var isOn: Bool

    init(_ title: String, setting: Setting) {
        self.title = title
        _isOn = AppStorage(wrappedValue: true, setting.rawValue)
    }

    var body: some View {
        Toggle(title, isOn: $isOn)
    }
}

struct FocusLengthStepper: View {
    private let title: String
    @AppStorage private var minutes: Int

    init(_ title: String, length: FocusLength) {
        self.title = title
        _minutes = AppStorage(wrappedValue: length.defaultMinutes, length.rawValue)
    }

    var body: some View {
        Stepper(value: $minutes, in: 5...120, step: 5) {
            LabeledContent(title, value: "\(minutes) min")
        }
    }
}
