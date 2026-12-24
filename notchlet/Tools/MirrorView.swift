import AVFoundation
import SwiftUI

struct MirrorView: View {
    let preview: AVCaptureVideoPreviewLayer
    let isBlocked: Bool

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        ZStack {
            if isBlocked {
                Text("Allow the camera in System Settings > Privacy & Security")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(20)
            } else {
                CameraPicture(preview: preview)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: IslandLayout.mirrorHeight)
        .background(.white.opacity(0.1), in: shape)
        .clipShape(shape)
        .accessibilityLabel("Mirror")
    }
}

struct CameraPicture: NSViewRepresentable {
    let preview: AVCaptureVideoPreviewLayer

    func makeNSView(context: Context) -> CameraPictureView {
        CameraPictureView(preview: preview)
    }

    func updateNSView(_ view: CameraPictureView, context: Context) {}
}

final class CameraPictureView: NSView {
    private let preview: AVCaptureVideoPreviewLayer

    init(preview: AVCaptureVideoPreviewLayer) {
        self.preview = preview
        super.init(frame: .zero)
        wantsLayer = true
        layer?.addSublayer(preview)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        preview.frame = bounds
        CATransaction.commit()
    }
}
