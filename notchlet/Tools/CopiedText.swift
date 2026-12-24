import SwiftUI

struct CopiedText: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let preview: String

    init?(_ text: String) {
        let start = text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(200)
        guard !start.isEmpty else { return nil }
        self.text = text
        preview = start.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    var isLink: Bool {
        preview.wholeMatch(of: #/https?://\S+/#) != nil
    }

    var color: Color? {
        guard let match = preview.wholeMatch(of: #/\#([0-9a-fA-F]{6})/#), let hex = Int(match.1, radix: 16) else { return nil }
        return Color(
            red: Double(hex >> 16) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
