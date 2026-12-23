import SwiftUI

struct CopiedPage: View {
    let copied: [CopiedText]
    let isBlocked: Bool
    let copy: (CopiedText) -> Void
    let clear: () -> Void
    @State private var clicked: UUID?

    private let columns = [GridItem(.adaptive(minimum: 230), spacing: 8)]

    var body: some View {
        Group {
            if isBlocked {
                AllowPasteButton()
            } else if copied.isEmpty {
                Text("Text you copy will show here")
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 8) {
                    list
                    Button(action: clear) {
                        Image(systemName: "xmark")
                    }
                    .buttonStyle(IconButtonStyle())
                    .help("Clear the list")
                    .accessibilityLabel("Clear copied things")
                }
            }
        }
        .font(.system(.subheadline, design: .rounded, weight: .semibold))
        .padding(.top, 2)
        .padding(.bottom, 14)
        .animation(.snappy, value: copied)
        .animation(.snappy, value: clicked)
        .task(id: clicked) {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            clicked = nil
        }
    }

    private var list: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 5) {
                ForEach(copied) { item in
                    CopiedRow(item: item, isClicked: clicked == item.id) {
                        clicked = item.id
                        copy(item)
                    }
                }
            }
        }
        .scrollIndicators(.never)
    }
}

struct CopiedRow: View {
    let item: CopiedText
    let isClicked: Bool
    let copy: () -> Void

    var body: some View {
        Button(action: copy) {
            ZStack {
                if isClicked {
                    Label("Copied", systemImage: "checkmark")
                        .foregroundStyle(.green)
                        .transition(.blurReplace)
                } else {
                    HStack(spacing: 8) {
                        icon
                            .frame(width: 16)
                        Text(verbatim: item.preview)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .transition(.blurReplace)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(RowButtonStyle())
        .help("Click to copy again")
        .accessibilityLabel(item.preview)
        .accessibilityHint("Copies it again")
    }

    @ViewBuilder
    private var icon: some View {
        if let color = item.color {
            Circle()
                .fill(color)
                .overlay { Circle().strokeBorder(.white.opacity(0.3)) }
                .frame(width: 14, height: 14)
        } else {
            Image(systemName: item.isLink ? "link" : "text.alignleft")
                .foregroundStyle(.secondary)
        }
    }
}

struct AllowPasteButton: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            guard let settings = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Pasteboard") else { return }
            openURL(settings)
        } label: {
            Label("Allow notchlet in Privacy & Security > Paste from Other Apps", systemImage: "hand.raised.fill")
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(RowButtonStyle(height: 44))
    }
}

struct RowButtonStyle: ButtonStyle {
    var height: CGFloat = 28

    private let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 10)
            .frame(height: height)
            .background(.white.opacity(configuration.isPressed ? 0.22 : 0.1), in: shape)
            .contentShape(shape)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
