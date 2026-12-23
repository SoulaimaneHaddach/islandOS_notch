import SwiftUI

struct SoundWave: View {
    let isPlaying: Bool

    var body: some View {
        Image(systemName: "waveform")
            .foregroundStyle(.pink)
            .symbolEffect(.variableColor.iterative, isActive: isPlaying)
    }
}
