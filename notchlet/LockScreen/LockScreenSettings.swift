import SwiftUI

struct LockScreenSettings: View {
    @AppStorage(Setting.lockScreenMusic.rawValue) private var showsMusic = true
    @AppStorage(MusicGlass.key) private var glass = MusicGlass.defaultAmount

    var body: some View {
        Section("Lock screen") {
            SettingToggle("Lock at the notch", setting: .lockScreenLock)
            Toggle("Music card", isOn: $showsMusic)
            if showsMusic {
                preview
                Slider(value: $glass, in: 0...1) {
                    Text("Card look")
                } minimumValueLabel: {
                    Text("Dark")
                } maximumValueLabel: {
                    Text("Glass")
                }
            }
        }
    }

    private var preview: some View {
        HStack(spacing: 10) {
            Image(systemName: "music.note")
                .frame(width: 36, height: 36)
                .background(Color.pink.gradient, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text("Song")
                    .font(.headline)
                Text("Artist")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "play.fill")
        }
        .padding(.horizontal, 14)
        .foregroundStyle(.white)
        .frame(width: 230, height: 60)
        .modifier(DarkGlass(shape: RoundedRectangle(cornerRadius: 14, style: .continuous), amount: glass))
        .environment(\.colorScheme, .dark)
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(
            LinearGradient(colors: [.orange, .pink, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .accessibilityHidden(true)
    }
}
