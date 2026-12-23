import SwiftUI

struct PageButtons: View {
    let pages: [IslandPage]
    let current: IslandPage
    let isGitHubNextToSong: Bool
    let show: (IslandPage) -> Void

    var body: some View {
        HStack(spacing: 0) {
            if pages.count > 1 {
                ForEach(pages, id: \.self) { page in
                    Button { show(page) } label: {
                        Image(systemName: icon(of: page))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(page == current ? 0.95 : 0.4))
                            .frame(width: 22, height: 28)
                            .contentShape(Rectangle())
                    }
                    .help(name(of: page))
                    .accessibilityLabel(name(of: page))
                    .accessibilityAddTraits(page == current ? .isSelected : [])
                }
            }
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.25), value: current)
    }

    private func icon(of page: IslandPage) -> String {
        page == .gitHub && isGitHubNextToSong ? "timer" : page.icon
    }

    private func name(of page: IslandPage) -> String {
        page == .gitHub && isGitHubNextToSong ? "Focus timer" : page.name
    }
}
