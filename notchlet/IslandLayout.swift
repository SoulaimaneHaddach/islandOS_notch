import Foundation

struct IslandLayout {
    static let extraWidthPerSide: CGFloat = 0
    static let wideWidthPerSide: CGFloat = 58
    static let musicWidthPerSide: CGFloat = 40
    static let expandedWidth: CGFloat = 380
    static let expandedMusicWidth: CGFloat = 620
    static let toolsWidth: CGFloat = 258
    static let springMargin: CGFloat = 16
    static let toolsHeight: CGFloat = 58
    static let eventHeight: CGFloat = 48
    static let musicHeight: CGFloat = 110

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

    var musicSize: CGSize {
        CGSize(width: notchSize.width + Self.musicWidthPerSide * 2, height: notchSize.height)
    }

    var expandedSize: CGSize {
        if showsSong {
            return CGSize(width: Self.expandedMusicWidth, height: notchSize.height + Self.musicHeight)
        }
        return CGSize(
            width: max(Self.expandedWidth, wideSize.width),
            height: notchSize.height + Self.toolsHeight + (showsEvent ? Self.eventHeight : 0)
        )
    }

    var windowFrame: CGRect {
        frame(for: CGSize(
            width: Self.expandedMusicWidth + Self.springMargin * 2,
            height: notchSize.height + Self.musicHeight + Self.springMargin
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
