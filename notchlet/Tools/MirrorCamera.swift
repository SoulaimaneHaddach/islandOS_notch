import AVFoundation

@MainActor
final class MirrorCamera {
    let preview = AVCaptureVideoPreviewLayer()
    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "notchlet.camera")

    func prepare() async -> Bool {
        guard await AVCaptureDevice.requestAccess(for: .video) else { return false }
        if !session.inputs.isEmpty { return true }
        guard let camera = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: camera),
              session.canAddInput(input) else { return false }
        session.addInput(input)
        connectPreview()
        return true
    }

    func start() {
        queue.async { [session] in
            session.startRunning()
        }
    }

    func stop() {
        queue.async { [session] in
            session.stopRunning()
        }
    }

    private func connectPreview() {
        preview.session = session
        preview.videoGravity = .resizeAspectFill
        if let connection = preview.connection, connection.isVideoMirroringSupported {
            connection.automaticallyAdjustsVideoMirroring = false
            connection.isVideoMirrored = true
        }
    }
}
