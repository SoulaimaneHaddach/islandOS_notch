import SwiftUI

struct SongCover: View {
    let cover: NSImage?
    let player: MusicPlayer
    let size: CGFloat
    var roundness = 0.3

    var body: some View {
        ZStack {
            if let cover {
                Image(nsImage: cover)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: size * roundness, style: .continuous))
                    .transition(.opacity)
            } else {
                PlayerIcon(player: player, size: size)
                    .transition(.opacity)
            }
        }
        .animation(.smooth, value: cover)
    }
}
