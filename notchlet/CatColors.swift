import SwiftUI

struct CatColors {
    let fur: Color
    let darkFur: Color
    let eyes: Color

    static let orange = CatColors(
        fur: Color(red: 0.96, green: 0.64, blue: 0.29),
        darkFur: Color(red: 0.85, green: 0.51, blue: 0.18),
        eyes: .white
    )

    static let white = CatColors(
        fur: Color(red: 0.97, green: 0.96, blue: 0.95),
        darkFur: Color(red: 0.74, green: 0.74, blue: 0.79),
        eyes: Color(red: 0.55, green: 0.83, blue: 1)
    )
}
