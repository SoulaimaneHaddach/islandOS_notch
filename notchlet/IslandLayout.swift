import Foundation

struct IslandLayout {
    static let extraWidthPerSide: CGFloat = 0
    static let wideWidthPerSide: CGFloat = 58
    static let musicWidthPerSide: CGFloat = 40
    static let songWidthPerSide: CGFloat = 76
    static let songContentHeight: CGFloat = 52
    static let expandedWidth: CGFloat = 380
    static let springMargin: CGFloat = 16
    static let expandedContentHeight: CGFloat = 58
    static let eventHeight: CGFloat = 48
    static let musicControlsHeight: CGFloat = 50

    let screenFrame: CGRect
    let notchSize: CGSize
    let notchCenterX: CGFloat
    var showsSong = false
    var showsEvent = false

    var collapsedSize: CGSize {
        CGSize(width: notchSize.width + Self.extraWidthPerSide * 2, height: notchSize.height)
    }

    var wideSize: CGSize {
        CGSize(width: notchSize.width + Self.wideWidthPerSide * 2, height: notchSize.height)
    }

    var songSize: CGSize {
        CGSize(width: notchSize.width + Self.songWidthPerSide * 2, height: notchSize.height + Self.songContentHeight)
    }

    var musicSize: CGSize {
        CGSize(width: notchSize.width + Self.musicWidthPerSide * 2, height: notchSize.height)
    }

    var expandedSize: CGSize {
        CGSize(
            width: max(Self.expandedWidth, songSize.width),
            height: notchSize.height + Self.expandedContentHeight
                + (showsSong ? Self.musicControlsHeight : 0)
                + (showsEvent ? Self.eventHeight : 0)
        )
    }

    var windowFrame: CGRect {
        frame(for: CGSize(
            width: expandedSize.width + Self.springMargin * 2,
            height: notchSize.height + Self.expandedContentHeight + Self.musicControlsHeight
                + Self.eventHeight + Self.springMargin
        ))
    }

    func isMouseOnIsland(_ mouse: CGPoint, state: IslandState) -> Bool {
        var area = frame(for: state == .expanded ? expandedSize : collapsedSize)
        area.size.height += 10
        return area.contains(mouse)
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
