import SwiftUI

struct LockScreenMusic: View {
    private static let size = CGSize(width: 360, height: 168)
    private static let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
    private static let margin: CGFloat = 24
    private static let spaceForPassword: CGFloat = 0.26

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(MusicGlass.key) private var glass = MusicGlass.defaultAmount
    let island: IslandModel
    let lock: LockScreenModel
    let send: (MusicCommand) -> Void
    @State private var wasPlaying = false

    private var song: Song? {
        wasPlaying && !lock.isUnlocked ? island.song : nil
    }

    static func windowFrame(on screen: CGRect) -> CGRect {
        CGRect(
            x: screen.midX - size.width / 2,
            y: screen.minY + screen.height * spaceForPassword,
            width: size.width,
            height: size.height
        )
        .insetBy(dx: -margin, dy: -margin)
    }

    var body: some View {
        ZStack {
            if let song {
                card(for: song)
                    .transition(reduceMotion ? AnyTransition.opacity : AnyTransition.scale(scale: 0.94).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .animation(.smooth(duration: 0.3), value: song == nil)
        .onChange(of: island.song?.isPlaying, initial: true) { _, isPlaying in
            // A paused song stays here, so you can play it again without unlocking.
            if isPlaying == true {
                wasPlaying = true
            } else if isPlaying == nil {
                wasPlaying = false
            }
        }
    }

    private func card(for song: Song) -> some View {
        let isMoving = song.isPlaying && lock.isScreenOn
        return VStack(spacing: 12) {
            HStack(spacing: 12) {
                SongCover(cover: island.cover, player: song.player, size: 52, roundness: 0.18)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: song.title)
                        .font(.headline)
                    Text(verbatim: song.artist)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                SoundWave(isPlaying: isMoving, color: island.coverColor ?? .white)
            }
            SongProgress(song: song, color: .white, isSmooth: false)
                .environment(\.isOnScreen, isMoving)
            MusicControls(isPlaying: song.isPlaying, iconSize: 22, spacing: 28, send: send)
        }
        .padding(.horizontal, 20)
        .foregroundStyle(.white)
        .frame(width: Self.size.width, height: Self.size.height)
        .modifier(DarkGlass(shape: Self.shape, amount: glass))
        .environment(\.colorScheme, .dark)
    }
}
