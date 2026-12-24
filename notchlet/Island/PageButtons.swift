import SwiftUI

struct PageButtons: View {
    let pages: [IslandPage]
    let current: IslandPage
    let show: (IslandPage) -> Void

    var body: some View {
        HStack(spacing: 0) {
            if pages.count > 1 {
                ForEach(pages, id: \.self) { page in
                    Button { show(page) } label: {
                        Image(systemName: page.icon)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(page == current ? 0.95 : 0.4))
                            .frame(width: 22, height: 28)
                            .contentShape(Rectangle())
                    }
                    .help(page.name)
                    .accessibilityLabel(page.name)
                    .accessibilityAddTraits(page == current ? .isSelected : [])
                }
            }
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.25), value: current)
    }
}
