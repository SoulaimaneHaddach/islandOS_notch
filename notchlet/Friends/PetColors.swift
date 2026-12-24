import AppKit
import SwiftUI

struct PetColors {
    let main: Color
    let detail: Color
    let limbs: Color
    let eyes: Color
    let closedEyes: Color
    let outline: Color

    init(hex: Int) {
        let (red, green, blue) = Color.parts(of: hex)
        let brightness = red * 0.3 + green * 0.59 + blue * 0.11
        let isDark = brightness < 0.3
        let shade = { (amount: Double) in
            let change = { (part: Double) in isDark ? part + (1 - part) * amount : part * (1 - amount) }
            return Color(red: change(red), green: change(green), blue: change(blue))
        }
        main = Color(hex: hex)
        detail = shade(0.22)
        limbs = shade(0.45)
        closedEyes = isDark ? .white : .black
        outline = isDark ? .white.opacity(0.5) : .black.opacity(0.35)
        if isDark {
            eyes = Color(red: 1, green: 0.84, blue: 0.4)
        } else if brightness > 0.85 {
            eyes = Color(red: 0.55, green: 0.83, blue: 1)
        } else {
            eyes = .white
        }
    }
}

extension Color {
    var hex: Int {
        guard let color = NSColor(self).usingColorSpace(.sRGB) else { return 0xFFFFFF }
        let parts = [color.redComponent, color.greenComponent, color.blueComponent]
        return parts.reduce(0) { $0 * 256 + Int((min(max($1, 0), 1) * 255).rounded()) }
    }

    init(hex: Int) {
        let (red, green, blue) = Color.parts(of: hex)
        self.init(red: red, green: green, blue: blue)
    }

    static func parts(of hex: Int) -> (Double, Double, Double) {
        (Double(hex >> 16 & 255) / 255, Double(hex >> 8 & 255) / 255, Double(hex & 255) / 255)
    }
}
