import SwiftUI

enum MusicGlass {
    static let key = "musicGlass"
    static let defaultAmount = 0.4
}

// An amount of 0 is solid black, and 1 is clear glass.
struct DarkGlass<Outline: Shape>: ViewModifier {
    let shape: Outline
    let amount: Double

    func body(content: Content) -> some View {
        glass(content.background(.black.opacity(1 - amount), in: shape))
    }

    @ViewBuilder
    private func glass(_ content: some View) -> some View {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.ultraThinMaterial, in: shape)
        }
        #else
        content.background(.ultraThinMaterial, in: shape)
        #endif
    }
}
