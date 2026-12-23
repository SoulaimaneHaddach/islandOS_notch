import AVFoundation
import SwiftUI

struct MirrorView: View {
    let session: AVCaptureSession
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
                CameraPicture(session: session)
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
    let session: AVCaptureSession

    func makeNSView(context: Context) -> CameraPictureView {
        CameraPictureView(session: session)
    }

    func updateNSView(_ view: CameraPictureView, context: Context) {}
}

final class CameraPictureView: NSView {
    init(session: AVCaptureSession) {
        super.init(frame: .zero)
        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        if let connection = preview.connection, connection.isVideoMirroringSupported {
            connection.automaticallyAdjustsVideoMirroring = false
            connection.isVideoMirrored = true
        }
        layer = preview
        wantsLayer = true
    }

    required init?(coder: NSCoder) {
        nil
    }
}
