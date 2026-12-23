import SwiftUI

struct SongCover: View {
    let cover: NSImage?
    let player: MusicPlayer
    let size: CGFloat

    var body: some View {
        ZStack {
            if let cover {
                Image(nsImage: cover)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
                    .transition(.opacity)
            } else {
                PlayerIcon(player: player, size: size)
                    .transition(.opacity)
            }
        }
        .animation(.smooth, value: cover)
    }
}
