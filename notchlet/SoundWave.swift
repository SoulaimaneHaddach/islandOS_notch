import SwiftUI

struct SoundWave: View {
    let isPlaying: Bool
    let color: Color

    var body: some View {
        Image(systemName: "waveform")
            .foregroundStyle(color)
            .symbolEffect(.variableColor.iterative, isActive: isPlaying)
    }
}
