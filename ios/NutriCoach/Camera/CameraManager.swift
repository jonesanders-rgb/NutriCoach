import AVFoundation
import UIKit

@Observable
final class CameraManager: NSObject {
    var capturedImage: UIImage?
    var isSessionRunning = false
    var error: String?

    private let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var continuation: CheckedContinuation<UIImage?, Never>?

    func setupSession() {
        guard !isSessionRunning else { return }

        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            error = "Camera not available"
            return
        }

        if session.canAddInput(input) { session.addInput(input) }
        if session.canAddOutput(output) { session.addOutput(output) }

        session.commitConfiguration()
    }

    func startSession() {
        guard !session.isRunning else { return }
        Task.detached { [weak self] in
            self?.session.startRunning()
            await MainActor.run { self?.isSessionRunning = true }
        }
    }

    func stopSession() {
        guard session.isRunning else { return }
        session.stopRunning()
        isSessionRunning = false
    }

    func capturePhoto() async -> UIImage? {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            let settings = AVCapturePhotoSettings()
            output.capturePhoto(with: settings, delegate: self)
        }
    }
}

extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            continuation?.resume(returning: nil)
            continuation = nil
            return
        }
        capturedImage = image
        continuation?.resume(returning: image)
        continuation = nil
    }
}
