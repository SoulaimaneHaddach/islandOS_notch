import AppKit

// Apple has no official way to draw on the lock screen. This asks SkyLight, a hidden
// part of macOS, for a layer above it. A macOS update can change or block this.
@MainActor
final class LockScreenSpace {
    private typealias MainConnection = @convention(c) () -> Int32
    private typealias CreateSpace = @convention(c) (Int32, Int32, Int32) -> Int32
    private typealias SetLevel = @convention(c) (Int32, Int32, Int32) -> Int32
    private typealias ShowSpaces = @convention(c) (Int32, CFArray) -> Int32
    private typealias AddWindows = @convention(c) (Int32, Int32, CFArray, Int32) -> Int32

    private static let levelAboveLockScreen: Int32 = 400
    private static let moveFromOtherSpaces: Int32 = 7

    private let library = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/SkyLight", RTLD_NOW)
    private var space: Int32?

    func add(_ window: NSWindow) {
        guard let mainConnection = function("SLSMainConnectionID", as: MainConnection.self),
              let createSpace = function("SLSSpaceCreate", as: CreateSpace.self),
              let setLevel = function("SLSSpaceSetAbsoluteLevel", as: SetLevel.self),
              let showSpaces = function("SLSShowSpaces", as: ShowSpaces.self),
              let addWindows = function("SLSSpaceAddWindowsAndRemoveFromSpaces", as: AddWindows.self) else { return }
        let connection = mainConnection()
        let space = self.space ?? createSpace(connection, 1, 0)
        self.space = space
        _ = setLevel(connection, space, Self.levelAboveLockScreen)
        _ = showSpaces(connection, [NSNumber(value: space)] as CFArray)
        _ = addWindows(connection, space, [NSNumber(value: window.windowNumber)] as CFArray, Self.moveFromOtherSpaces)
    }

    private func function<T>(_ name: String, as type: T.Type) -> T? {
        guard let library, let symbol = dlsym(library, name) else { return nil }
        return unsafeBitCast(symbol, to: type)
    }
}
