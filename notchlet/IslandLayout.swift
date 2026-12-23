import Foundation

struct IslandLayout {
    static let extraWidthPerSide: CGFloat = 12
    static let expandedWidth: CGFloat = 380
    static let expandedContentHeight: CGFloat = 90

    let screenFrame: CGRect
    let notchSize: CGSize
    let notchCenterX: CGFloat

    var collapsedSize: CGSize {
        CGSize(width: notchSize.width + Self.extraWidthPerSide * 2, height: notchSize.height)
    }

    var expandedSize: CGSize {
        CGSize(
            width: max(Self.expandedWidth, collapsedSize.width),
            height: notchSize.height + Self.expandedContentHeight
        )
    }

    var windowFrame: CGRect {
        frame(for: expandedSize)
    }

    func isMouseOnIsland(_ mouse: CGPoint, isExpanded: Bool) -> Bool {
        var area = frame(for: isExpanded ? expandedSize : collapsedSize)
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
