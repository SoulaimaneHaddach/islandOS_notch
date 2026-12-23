import SwiftUI

struct SongRow: View {
    let song: Song

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "music.note")
                .font(.title3)
                .foregroundStyle(.pink)
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: song.title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                if !song.artist.isEmpty {
                    Text(verbatim: song.artist)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            Spacer(minLength: 8)
            Image(systemName: "waveform")
                .font(.title3)
                .foregroundStyle(.pink)
                .symbolEffect(.variableColor.iterative, isActive: song.isPlaying)
        }
    }
}
