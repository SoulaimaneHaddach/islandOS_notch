import Foundation

struct IslandLayout {
    static let wideWidthPerSide: CGFloat = 58
    static let musicWidthPerSide: CGFloat = 40
    static let expandedWidth: CGFloat = 400
    static let expandedMusicWidth: CGFloat = 660
    static let toolsWidth: CGFloat = 298
    static let springMargin: CGFloat = 36
    static let toolsHeight: CGFloat = 58
    static let eventHeight: CGFloat = 48
    static let musicHeight: CGFloat = 110
    static let shelfHeight: CGFloat = 68
    static let mirrorHeight: CGFloat = 153
    static let smallPageHeight: CGFloat = 77

    let screenFrame: CGRect
    let notchSize: CGSize
    let notchCenterX: CGFloat
    var showsSong = false
    var showsEvent = false
    var showsShelf = false
    var showsMirror = false
    var page = IslandPage.home

    var collapsedSize: CGSize {
        notchSize
    }

    var wideSize: CGSize {
        CGSize(width: notchSize.width + Self.wideWidthPerSide * 2, height: notchSize.height)
    }

    var musicSize: CGSize {
        CGSize(width: notchSize.width + Self.musicWidthPerSide * 2, height: notchSize.height)
    }

    var expandedSize: CGSize {
        let width = showsSong ? Self.expandedMusicWidth : max(Self.expandedWidth, wideSize.width)
        let toolsHeight = Self.toolsHeight + (showsEvent ? Self.eventHeight : 0)
        if page != .home {
            let height = showsSong ? Self.musicHeight : max(toolsHeight, Self.smallPageHeight)
            return CGSize(width: width, height: notchSize.height + height)
        }
        let shelfHeight = showsShelf ? Self.shelfHeight : 0
        if showsSong {
            let songHeight = showsMirror ? Self.mirrorHeight + 28 : Self.musicHeight
            return CGSize(width: width, height: notchSize.height + songHeight + shelfHeight)
        }
        let mirrorHeight = showsMirror ? Self.mirrorHeight + 12 : 0
        return CGSize(width: width, height: notchSize.height + toolsHeight + mirrorHeight + shelfHeight)
    }

    var windowFrame: CGRect {
        frame(for: CGSize(
            width: Self.expandedMusicWidth + Self.springMargin * 2,
            height: notchSize.height + Self.toolsHeight + Self.eventHeight + Self.mirrorHeight + 12
                + Self.shelfHeight + Self.springMargin
        ))
    }

    func isMouseOnIsland(_ mouse: CGPoint, state: IslandState) -> Bool {
        isMouse(mouse, on: state == .expanded ? expandedSize : collapsedSize)
    }

    func isMouse(_ mouse: CGPoint, on size: CGSize) -> Bool {
        var area = frame(for: size)
        area.size.height += 10
        return area.contains(mouse)
    }

    func isMouseOnShelf(_ mouse: CGPoint) -> Bool {
        page == .home && showsShelf && mouse.y < frame(for: expandedSize).minY + Self.shelfHeight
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
