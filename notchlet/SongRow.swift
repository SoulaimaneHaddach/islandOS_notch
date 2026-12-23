import SwiftUI

struct SongRow<Trailing: View>: View {
    let song: Song
    let cover: NSImage?
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 10) {
            SongCover(cover: cover, player: song.player, size: 38)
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
            trailing
        }
    }
}
