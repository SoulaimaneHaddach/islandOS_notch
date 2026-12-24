import SwiftUI

struct SongPanel: View {
    let song: Song
    let cover: NSImage?
    let color: Color?
    let send: (MusicCommand) -> Void

    var body: some View {
        HStack(spacing: 14) {
            SongCover(cover: cover, player: song.player, size: 82)
            VStack(spacing: 3) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: song.title)
                        .font(.system(.headline, design: .rounded))
                    Text(verbatim: song.artist)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                SongProgress(song: song, color: color ?? .white)
                MusicControls(isPlaying: song.isPlaying, send: send)
            }
        }
    }
}
