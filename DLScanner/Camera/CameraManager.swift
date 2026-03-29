import AVFoundation
import UIKit

final class CameraManager: NSObject, ObservableObject {
    let captureSession = AVCaptureSession()
    @Published var isTorchOn = false
    @Published var cameraPermissionGranted = false

    private var videoDevice: AVCaptureDevice?
    private let sessionQueue = DispatchQueue(label: "com.dlscanner.camera")

    override init() {
        super.init()
    }

    func requestPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraPermissionGranted = true
            setupSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.cameraPermissionGranted = granted
                    if granted {
                        self?.setupSession()
                    }
                }
            }
        default:
            cameraPermissionGranted = false
        }
    }

    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self, !self.captureSession.isRunning else { return }
            self.captureSession.startRunning()
        }
    }

    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self, self.captureSession.isRunning else { return }
            self.captureSession.stopRunning()
        }
    }

    func toggleTorch() {
        guard let device = videoDevice, device.hasTorch else { return }
        do {
            try device.lockForConfiguration()
            let newMode: AVCaptureDevice.TorchMode = device.torchMode == .on ? .off : .on
            device.torchMode = newMode
            device.unlockForConfiguration()
            DispatchQueue.main.async {
                self.isTorchOn = newMode == .on
            }
        } catch {
            // Torch toggle failed silently
        }
    }

    var videoOutput: AVCaptureVideoDataOutput? {
        captureSession.outputs.first as? AVCaptureVideoDataOutput
    }

    // MARK: - Private

    private func setupSession() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.captureSession.beginConfiguration()
            self.captureSession.sessionPreset = .high

            // Add video input
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                self.captureSession.commitConfiguration()
                return
            }
            self.videoDevice = device

            // Enable auto-focus for barcode reading
            if device.isFocusModeSupported(.continuousAutoFocus) {
                try? device.lockForConfiguration()
                device.focusMode = .continuousAutoFocus
                device.unlockForConfiguration()
            }

            guard let input = try? AVCaptureDeviceInput(device: device) else {
                self.captureSession.commitConfiguration()
                return
            }

            if self.captureSession.canAddInput(input) {
                self.captureSession.addInput(input)
            }

            // Add video output for Vision framework processing
            let output = AVCaptureVideoDataOutput()
            output.alwaysDiscardsLateVideoFrames = true
            output.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
            ]

            if self.captureSession.canAddOutput(output) {
                self.captureSession.addOutput(output)
            }

            self.captureSession.commitConfiguration()
        }
    }
}
