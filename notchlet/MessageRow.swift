import SwiftUI

struct MessageRow: View {
    let message: IslandMessage

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: message.isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.title3)
                .foregroundStyle(message.isSuccess ? .green : .red)
            Text(verbatim: message.text)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
    }
}
