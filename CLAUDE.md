# CLAUDE.md

## Project Overview

DL Scanner is an iOS app (SwiftUI, iOS 16+) that scans PDF417 barcodes on U.S. driver's licenses and displays the decoded AAMVA data. It is a stateless viewer — no data persistence, no networking.

## Build & Run

- Open `DLScanner.xcodeproj` in Xcode
- Requires a physical device for camera/barcode functionality (Simulator has no camera)
- Run tests: `xcodebuild test -scheme DLScanner -destination 'platform=iOS Simulator,name=iPhone 15'`

## Architecture

- **SwiftUI** with UIKit bridging for camera preview (`UIViewRepresentable`)
- **Vision framework** (`VNDetectBarcodesRequest`) for PDF417 detection
- **AVFoundation** (`AVCaptureSession`) for camera feed
- No third-party dependencies

## Key Design Decisions

- Parser uses both line-by-line extraction and regex fallback for robustness across AAMVA versions 1-10+
- Non-DL PDF417 barcodes show a 2-second toast and resume scanning (not silent ignore)
- `DriversLicense` is a plain struct — no persistence, no Codable needed
- Camera permission is requested on first launch; denial shows a settings redirect

## Code Conventions

- No third-party dependencies — Apple frameworks only
- Semantic SwiftUI colors throughout (supports light/dark mode automatically)
- All AAMVA field decoding (sex, eye color, height, dates) lives in `AAMVAFieldDefinitions`
- Test fixtures use hardcoded AAMVA payloads representing different states and versions

## Privacy Constraints

- No CoreData, UserDefaults (for scan data), file writes, or network calls
- No analytics, crash reporting, or tracking of any kind
- Camera is the only device permission used
