import SwiftUI

struct LockScreenView: View {
    // Free space around the island, so the window never cuts its corners.
    static let margin: CGFloat = 12

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let island: IslandModel
    let lock: LockScreenModel

    // After unlocking, the lock turns into whatever the normal island shows below it:
    // it shrinks into an empty notch, or fades into the song or the timer.
    private var isShrinking: Bool {
        lock.isLeaving && island.state == .collapsed
    }

    private var isFading: Bool {
        lock.isLeaving && island.state != .collapsed
    }

    private var size: CGSize {
        if isShrinking { return island.collapsedSize }
        return lock.isUnlocked && island.state != .collapsed ? island.size : island.musicSize
    }

    private var shape: IslandShape {
        isShrinking ? .notch : .wide
    }

    private var motion: Animation {
        reduceMotion ? .easeInOut(duration: 0.2) : .smooth(duration: 0.3)
    }

    var body: some View {
        shape
            .fill(.black)
            .overlay(alignment: .leading) { icon }
            .clipShape(shape)
            .frame(width: size.width, height: size.height)
            .opacity(isFading ? 0 : 1)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .animation(motion, value: lock.isUnlocked)
            .animation(motion, value: lock.isLeaving)
    }

    private var icon: some View {
        Image(systemName: lock.isUnlocked ? "lock.open.fill" : "lock.fill")
            .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
            .animation(.smooth(duration: 0.25), value: lock.isUnlocked)
            .opacity(lock.isLeaving ? 0 : 1)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: IslandLayout.musicWidthPerSide)
            .padding(.leading, 2)
            .accessibilityLabel(lock.isUnlocked ? "Unlocked" : "Locked")
    }
}
