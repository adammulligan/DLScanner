import AVFoundation
import Vision

final class BarcodeDetector: NSObject, ObservableObject {
    @Published var detectedPayload: String?
    @Published var errorMessage: String?

    private var isProcessing = false
    private let detectionQueue = DispatchQueue(label: "com.dlscanner.barcode", qos: .userInitiated)

    func attach(to cameraManager: CameraManager) {
        guard let output = cameraManager.videoOutput else {
            // Retry after a short delay to allow session setup to complete
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.retryAttach(to: cameraManager, attempts: 5)
            }
            return
        }
        output.setSampleBufferDelegate(self, queue: detectionQueue)
    }

    private func retryAttach(to cameraManager: CameraManager, attempts: Int) {
        guard attempts > 0 else { return }
        if let output = cameraManager.videoOutput {
            output.setSampleBufferDelegate(self, queue: detectionQueue)
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.retryAttach(to: cameraManager, attempts: attempts - 1)
            }
        }
    }

    func reset() {
        DispatchQueue.main.async {
            self.detectedPayload = nil
            self.errorMessage = nil
        }
        isProcessing = false
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension BarcodeDetector: AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        // Skip if we already have a result or are processing
        guard detectedPayload == nil, !isProcessing else { return }
        isProcessing = true

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            isProcessing = false
            return
        }

        let request = VNDetectBarcodesRequest { [weak self] request, error in
            defer { self?.isProcessing = false }

            if let error {
                DispatchQueue.main.async {
                    self?.errorMessage = error.localizedDescription
                }
                return
            }

            guard let results = request.results as? [VNBarcodeObservation] else { return }

            // Find first PDF417 barcode
            for result in results {
                if result.symbology == .pdf417, let payload = result.payloadStringValue {
                    // Validate it's AAMVA data
                    let parser = AAMVAParser()
                    do {
                        let _ = try parser.parse(payload)
                        DispatchQueue.main.async {
                            self?.detectedPayload = payload
                        }
                        return
                    } catch {
                        DispatchQueue.main.async {
                            self?.errorMessage = "Not a driver's license barcode"
                        }
                        // Clear error after 2 seconds and keep scanning
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            self?.errorMessage = nil
                        }
                        return
                    }
                }
            }
        }

        request.symbologies = [.pdf417]

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        try? handler.perform([request])
    }
}
