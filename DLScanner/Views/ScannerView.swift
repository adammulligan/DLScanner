import SwiftUI
import AVFoundation

struct ScannerView: View {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var barcodeDetector = BarcodeDetector()
    @State private var scannedLicense: DriversLicense?
    @State private var showResults = false

    var body: some View {
        NavigationStack {
            ZStack {
                if cameraManager.cameraPermissionGranted {
                    CameraPreviewView(session: cameraManager.captureSession)
                        .ignoresSafeArea()

                    ScannerOverlayView(
                        isTorchOn: cameraManager.isTorchOn,
                        errorMessage: barcodeDetector.errorMessage,
                        onTorchToggle: { cameraManager.toggleTorch() }
                    )
                } else {
                    permissionDeniedView
                }
            }
            .navigationDestination(isPresented: $showResults) {
                if let license = scannedLicense {
                    ResultsView(license: license) {
                        scannedLicense = nil
                        showResults = false
                        barcodeDetector.reset()
                        cameraManager.startSession()
                    }
                }
            }
            .onAppear {
                cameraManager.requestPermission()
            }
            .onChange(of: cameraManager.cameraPermissionGranted) { granted in
                if granted {
                    cameraManager.startSession()
                    barcodeDetector.attach(to: cameraManager)
                }
            }
            .onChange(of: barcodeDetector.detectedPayload) { payload in
                guard let payload else { return }
                let parser = AAMVAParser()
                if let license = try? parser.parse(payload) {
                    // Haptic feedback
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)

                    scannedLicense = license
                    cameraManager.stopSession()
                    showResults = true
                }
            }
        }
    }

    private var permissionDeniedView: some View {
        VStack(spacing: 20) {
            Image(systemName: "camera.fill")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Camera Access Required")
                .font(.title2)
                .fontWeight(.semibold)

            Text("DL Scanner needs camera access to scan driver's license barcodes. Please enable it in Settings.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

// MARK: - Camera Preview UIViewRepresentable

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        uiView.previewLayer.session = session
    }
}

final class CameraPreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }
}
