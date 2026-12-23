import Foundation

struct IslandLayout {
    static let extraWidthPerSide: CGFloat = 0
    static let wideWidthPerSide: CGFloat = 58
    static let musicWidthPerSide: CGFloat = 40
    static let expandedWidth: CGFloat = 380
    static let expandedMusicWidth: CGFloat = 660
    static let toolsWidth: CGFloat = 298
    static let springMargin: CGFloat = 16
    static let toolsHeight: CGFloat = 58
    static let eventHeight: CGFloat = 48
    static let musicHeight: CGFloat = 110
    static let shelfHeight: CGFloat = 68
    static let mirrorHeight: CGFloat = 153

    let screenFrame: CGRect
    let notchSize: CGSize
    let notchCenterX: CGFloat
    var showsSong = false
    var showsEvent = false
    var showsShelf = false
    var showsMirror = false

    var collapsedSize: CGSize {
        CGSize(width: notchSize.width + Self.extraWidthPerSide * 2, height: notchSize.height)
    }

    var wideSize: CGSize {
        CGSize(width: notchSize.width + Self.wideWidthPerSide * 2, height: notchSize.height)
    }

    var musicSize: CGSize {
        CGSize(width: notchSize.width + Self.musicWidthPerSide * 2, height: notchSize.height)
    }

    var expandedSize: CGSize {
        let shelfHeight = showsShelf ? Self.shelfHeight : 0
        if showsSong {
            let songHeight = showsMirror ? Self.mirrorHeight + 28 : Self.musicHeight
            return CGSize(width: Self.expandedMusicWidth, height: notchSize.height + songHeight + shelfHeight)
        }
        let toolsHeight = Self.toolsHeight + (showsEvent ? Self.eventHeight : 0)
        let mirrorHeight = showsMirror ? Self.mirrorHeight + 12 : 0
        return CGSize(
            width: max(Self.expandedWidth, wideSize.width),
            height: notchSize.height + toolsHeight + mirrorHeight + shelfHeight
        )
    }

    var windowFrame: CGRect {
        frame(for: CGSize(
            width: Self.expandedMusicWidth + Self.springMargin * 2,
            height: notchSize.height + Self.toolsHeight + Self.eventHeight + Self.mirrorHeight + 12
                + Self.shelfHeight + Self.springMargin
        ))
    }

    func isMouseOnIsland(_ mouse: CGPoint, state: IslandState) -> Bool {
        var area = frame(for: state == .expanded ? expandedSize : collapsedSize)
        area.size.height += 10
        return area.contains(mouse)
    }

    func catLook(at mouse: CGPoint) -> Double? {
        let distance = CGSize(width: mouse.x - notchCenterX, height: screenFrame.maxY - mouse.y)
        guard abs(distance.width) < 260, distance.height < 160 else { return nil }
        return (distance.width / 260 * 4).rounded() / 4
    }

    private func frame(for size: CGSize) -> CGRect {
        CGRect(
            x: notchCenterX - size.width / 2,
            y: screenFrame.maxY - size.height,
            width: size.width,
            height: size.height
        )
    }
}
