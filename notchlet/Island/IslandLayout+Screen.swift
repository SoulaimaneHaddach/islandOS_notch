import AppKit

extension IslandLayout {
    init(screen: NSScreen) {
        screenFrame = screen.frame
        if let left = screen.auxiliaryTopLeftArea,
           let right = screen.auxiliaryTopRightArea {
            notchSize = CGSize(width: right.minX - left.maxX, height: screen.safeAreaInsets.top)
            notchCenterX = (left.maxX + right.minX) / 2
        } else {
            notchSize = CGSize(width: 180, height: 32)
            notchCenterX = screen.frame.midX
        }
    }
}

extension NSScreen {
    static var forIsland: NSScreen? {
        screens.first { $0.safeAreaInsets.top > 0 } ?? screens.first
    }
}
