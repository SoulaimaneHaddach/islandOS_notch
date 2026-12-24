import SwiftUI

struct FriendSettings: View {
    private let title: String
    private let colors = [0xF5A34A, 0xF7F5F2, 0xD6E0F0, 0x2E2E36, 0xF7A8C4, 0x7DB8F5, 0x8FD19E, 0xB79CF0]
    @AppStorage private var kind: PetKind
    @AppStorage private var color: Int

    init(_ title: String, friend: Friend) {
        self.title = title
        _kind = AppStorage(wrappedValue: friend.defaultKind, friend.kindKey)
        _color = AppStorage(wrappedValue: friend.defaultColor, friend.colorKey)
    }

    var body: some View {
        Section(title) {
            HStack {
                PetBody(kind: kind, pose: .sitting, look: 0.3, color: color)
                    .frame(width: 40, height: 26)
                Picker("Who", selection: $kind) {
                    Text("Cat").tag(PetKind.cat)
                    Text("Robot").tag(PetKind.robot)
                    Text("Nobody").tag(PetKind.nobody)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            if kind != .nobody {
                HStack(spacing: 8) {
                    ForEach(colors, id: \.self) { choice in
                        colorButton(choice)
                    }
                    Spacer()
                    ColorPicker("Any color", selection: anyColor, supportsOpacity: false)
                        .labelsHidden()
                        .help("Pick any color")
                }
            }
        }
    }

    private var anyColor: Binding<Color> {
        Binding(get: { Color(hex: color) }, set: { color = $0.hex })
    }

    private func colorButton(_ choice: Int) -> some View {
        Button {
            color = choice
        } label: {
            Circle()
                .fill(Color(hex: choice))
                .overlay(Circle().strokeBorder(Color.primary.opacity(0.2)))
                .frame(width: 18, height: 18)
                .padding(3)
                .overlay(Circle().strokeBorder(Color.accentColor, lineWidth: color == choice ? 2 : 0))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Color \(String(format: "%06X", choice))")
    }
}
