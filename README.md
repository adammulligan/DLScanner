# DL Scanner

A clean, privacy-first iOS app that scans the PDF417 barcode on the back of U.S. driver's licenses and displays the encoded data in a readable format.

## Features

- **Instant scanning** — camera activates immediately, no tap required
- **Full AAMVA support** — parses all versions (1-10+) of the AAMVA DL/ID Card Design Standard
- **Complete data display** — personal info, license details, address, and all jurisdiction-specific fields
- **Privacy by design** — no data persistence, no network calls, no analytics, no tracking
- **Dark mode & Dynamic Type** — fully supports system appearance and accessibility settings

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Physical device with camera (barcode scanning not available in Simulator)

## Project Structure

```
DLScanner/
├── DLScannerApp.swift                # App entry point
├── Models/
│   ├── AAMVAParser.swift             # AAMVA PDF417 payload parser
│   ├── DriversLicense.swift          # Parsed license data model
│   └── AAMVAFieldDefinitions.swift   # Element ID mappings & value decoders
├── Views/
│   ├── ScannerView.swift             # Camera preview + barcode detection
│   ├── ScannerOverlayView.swift      # Guide frame, instructions, torch toggle
│   ├── ResultsView.swift             # Parsed data display
│   └── FieldRowView.swift            # Reusable label/value row
├── Camera/
│   ├── CameraManager.swift           # AVCaptureSession setup & lifecycle
│   └── BarcodeDetector.swift         # Vision framework barcode detection
└── Extensions/
    └── Date+Formatting.swift         # AAMVA date parsing utilities
```

## How It Works

1. Open the app — camera viewfinder is immediately active
2. Point camera at the barcode on the back of a driver's license
3. Barcode is detected and decoded automatically
4. Results screen displays all decoded fields organized by section
5. Tap "Scan Another" to scan again

## Privacy

- Camera is the only permission required
- No data is stored, transmitted, or logged
- All processing happens on-device in memory
- App Store privacy label: **Data Not Collected**

## Testing

Unit tests cover the AAMVA parser across multiple states, AAMVA versions, and edge cases:

```
xcodebuild test -scheme DLScanner -destination 'platform=iOS Simulator,name=iPhone 15'
```

## License

All rights reserved.
