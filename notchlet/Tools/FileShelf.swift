import SwiftUI

struct FileShelf: View {
    let files: [URL]
    let isDropping: Bool
    let onDragMove: () -> Void
    let remove: (URL) -> Void
    let clear: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)

    var body: some View {
        HStack(spacing: 8) {
            if files.isEmpty {
                Label("Drop files here", systemImage: "tray.and.arrow.down")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 4) {
                        ForEach(files, id: \.self) { file in
                            FileTile(file: file, onDragMove: onDragMove) { remove(file) }
                        }
                    }
                }
                .scrollIndicators(.never)
                Button(action: clear) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(IconButtonStyle())
                .accessibilityLabel("Clear files")
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 56)
        .background(.white.opacity(isDropping ? 0.2 : 0.1), in: shape)
        .overlay {
            shape
                .strokeBorder(.white.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                .opacity(isDropping ? 1 : 0)
        }
        .animation(.snappy, value: isDropping)
        .animation(.snappy, value: files)
    }
}

struct FileTile: View {
    let file: URL
    let onDragMove: () -> Void
    let remove: () -> Void

    var body: some View {
        VStack(spacing: 2) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: file.path))
                .resizable()
                .frame(width: 30, height: 30)
            Text(verbatim: file.lastPathComponent)
                .font(.system(size: 9, weight: .medium))
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .frame(width: 58)
        .overlay {
            FileDragArea(file: file, onMove: onDragMove, onTaken: remove)
        }
        .help(file.lastPathComponent)
    }
}
