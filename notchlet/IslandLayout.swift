import Foundation

struct IslandLayout {
    static let extraWidthPerSide: CGFloat = 0
    static let wideWidthPerSide: CGFloat = 76
    static let messageContentHeight: CGFloat = 44
    static let expandedWidth: CGFloat = 380
    static let springMargin: CGFloat = 16
    static let expandedContentHeight: CGFloat = 176

    let screenFrame: CGRect
    let notchSize: CGSize
    let notchCenterX: CGFloat

    var collapsedSize: CGSize {
        CGSize(width: notchSize.width + Self.extraWidthPerSide * 2, height: notchSize.height)
    }

    var wideSize: CGSize {
        CGSize(width: notchSize.width + Self.wideWidthPerSide * 2, height: notchSize.height)
    }

    var messageSize: CGSize {
        CGSize(width: wideSize.width, height: notchSize.height + Self.messageContentHeight)
    }

    var expandedSize: CGSize {
        CGSize(
            width: max(Self.expandedWidth, wideSize.width),
            height: notchSize.height + Self.expandedContentHeight
        )
    }

    var windowFrame: CGRect {
        frame(for: CGSize(
            width: expandedSize.width + Self.springMargin * 2,
            height: expandedSize.height + Self.springMargin
        ))
    }

    func isMouseOnIsland(_ mouse: CGPoint, state: IslandState) -> Bool {
        var area = frame(for: size(for: state))
        area.size.height += 10
        return area.contains(mouse)
    }

    private func size(for state: IslandState) -> CGSize {
        switch state {
        case .collapsed, .message: collapsedSize
        case .charging, .focus, .focusDone, .eventSoon: wideSize
        case .expanded: expandedSize
        }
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
