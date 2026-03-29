import SwiftUI

struct ScannerOverlayView: View {
    let isTorchOn: Bool
    let errorMessage: String?
    let onTorchToggle: () -> Void

    @State private var pulseAnimation = false

    var body: some View {
        ZStack {
            // Semi-transparent background outside the guide area
            GeometryReader { geometry in
                let guideWidth = geometry.size.width * 0.85
                let guideHeight = guideWidth * 0.35
                let guideRect = CGRect(
                    x: (geometry.size.width - guideWidth) / 2,
                    y: (geometry.size.height - guideHeight) / 2,
                    width: guideWidth,
                    height: guideHeight
                )

                // Dark overlay with cutout
                Color.black.opacity(0.4)
                    .mask(
                        Rectangle()
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .frame(width: guideRect.width, height: guideRect.height)
                                    .blendMode(.destinationOut)
                            )
                    )

                // Corner brackets
                CornerBracketsView(rect: guideRect)
                    .opacity(pulseAnimation ? 1.0 : 0.6)
            }

            VStack {
                // Top area: instruction text + torch button
                HStack {
                    Spacer()

                    Text("Position the barcode within the frame")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(.black.opacity(0.5))
                        .clipShape(Capsule())

                    Spacer()
                }
                .overlay(alignment: .trailing) {
                    Button(action: onTorchToggle) {
                        Image(systemName: isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .padding(.trailing, 16)
                }
                .padding(.top, 60)

                Spacer()

                // Error message toast
                if let errorMessage {
                    Text(errorMessage)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.red.opacity(0.8))
                        .clipShape(Capsule())
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 40)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: errorMessage)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseAnimation = true
            }
        }
    }
}

// MARK: - Corner Brackets

private struct CornerBracketsView: View {
    let rect: CGRect
    private let bracketLength: CGFloat = 24
    private let lineWidth: CGFloat = 3

    var body: some View {
        Canvas { context, _ in
            let path = Path { p in
                // Top-left
                p.move(to: CGPoint(x: rect.minX, y: rect.minY + bracketLength))
                p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
                p.addLine(to: CGPoint(x: rect.minX + bracketLength, y: rect.minY))

                // Top-right
                p.move(to: CGPoint(x: rect.maxX - bracketLength, y: rect.minY))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + bracketLength))

                // Bottom-right
                p.move(to: CGPoint(x: rect.maxX, y: rect.maxY - bracketLength))
                p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
                p.addLine(to: CGPoint(x: rect.maxX - bracketLength, y: rect.maxY))

                // Bottom-left
                p.move(to: CGPoint(x: rect.minX + bracketLength, y: rect.maxY))
                p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
                p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - bracketLength))
            }

            context.stroke(
                path,
                with: .color(.white),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
            )
        }
    }
}
