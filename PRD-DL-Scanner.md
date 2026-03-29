# PRD: U.S. Driver's License Barcode Scanner

## Overview

An iOS app that scans the PDF417 barcode on the back of U.S. driver's licenses and displays the encoded data in a clear, readable format. No data is persisted — the app is a stateless viewer.

Target: **App Store release**. Framework: **SwiftUI**. Minimum iOS: **16.0**.

---

## Problem

The PDF417 barcode on the back of a U.S. driver's license encodes structured data per the AAMVA (American Association of Motor Vehicle Administrators) standard. There's no simple, well-designed tool to let someone see exactly what's encoded. Existing apps are either ad-laden, poorly designed, or overly complex.

---

## Core User Flow

1. Open app → camera viewfinder is immediately active
2. Point camera at the back of a driver's license
3. Barcode is detected and decoded automatically (no tap-to-scan)
4. Results screen displays all decoded fields in a clean, organized layout
5. User taps "Scan Another" to return to camera

That's it. No onboarding, no accounts, no settings beyond what's essential.

---

## Technical Requirements

### Barcode Scanning

- Use Apple's `VNDetectBarcodesRequest` (Vision framework) to detect and decode **PDF417** barcodes from the live camera feed
- Use `AVCaptureSession` with the rear camera for the live preview
- Auto-detect — no shutter button. Decode on first valid PDF417 detection
- Provide haptic feedback (`UINotificationFeedbackGenerator`) on successful scan
- Support both portrait and landscape card orientations without requiring the user to rotate their phone

### AAMVA Data Parsing

The PDF417 payload is a structured text string following the AAMVA DL/ID Card Design Standard. The parser must handle:

**Header parsing:**
- Compliance indicator: `@`
- Data element separator: `\n` (LF, 0x0A)
- Record separator: `\x1e` (RS, 0x1E)
- Segment terminator: `\r` (CR, 0x0D)
- File type: `ANSI ` or `AAMVA`
- AAMVA version number (the parser should support versions 1–10+)
- Number of subfile entries, and the subfile designators/offsets

**Subfile parsing:**
- Each subfile begins with a designator (e.g., `DL` for driver's license, `ZS`, `ZC`, etc. for jurisdiction-specific)
- Fields are three-character element IDs followed by the value, terminated by `\n`

**Required fields to extract and display (at minimum):**

| Element ID | Field | Display Label |
|---|---|---|
| DAC / DCT | First name | First Name |
| DCS | Last name | Last Name |
| DAD | Middle name | Middle Name |
| DBB | Date of birth | Date of Birth |
| DBA | Expiration date | Expiration Date |
| DBD | Issue date | Issue Date |
| DAQ | License number | License Number |
| DAG | Street address | Street Address |
| DAI | City | City |
| DAJ | State | State |
| DAK | Postal code | ZIP Code |
| DBC | Sex (1=M, 2=F, 9=Not specified) | Sex |
| DAY | Eye color | Eye Color |
| DAU | Height | Height |
| DCG | Country | Country |
| DCD | DL class | License Class |
| DCB | Restrictions | Restrictions |
| DCE | Endorsements | Endorsements |
| DDC | Vehicle class | Vehicle Class |

**Parsing rules:**
- Date fields (DBB, DBA, DBD) are encoded as `MMDDYYYY` — parse and display as `MM/DD/YYYY`
- Height (DAU) may be in format `FT IN` (e.g., `510` = 5'10") or metric — handle both
- Sex (DBC) should be decoded from numeric to human-readable
- Eye color codes (e.g., `BLU`, `BRN`, `GRN`, `HAZ`) should be displayed as full words
- Trim whitespace from all values
- Gracefully handle missing or unknown fields — display them as "—" or omit
- Unknown/unrecognized element IDs should be collected and displayed in a "Raw / Other Fields" section at the bottom so nothing is hidden from the user

### Data Handling

- **No persistence.** No CoreData, no UserDefaults for scan data, no files written
- Scanned data lives only in memory as a Swift struct for the duration of the results view
- When the user navigates back to the scanner, the previous result is discarded
- No analytics, no tracking, no network calls of any kind

---

## UI / UX Specification

### Screen 1: Scanner

- Full-screen camera preview with a subtle rounded-rect guide overlay indicating where to position the card (non-blocking — scanning works even if card is outside the guide)
- Semi-transparent instruction text at top: "Position the barcode within the frame"
- The guide overlay should subtly animate (e.g., corner brackets that pulse) to indicate the scanner is active
- A torch/flashlight toggle button (top-right) for low-light conditions
- Respect safe areas — no content under the Dynamic Island / notch

### Screen 2: Results

- Navigation title: "Scan Results"
- Organized into sections with section headers:
  - **Personal Information** (name, DOB, sex, eye color, height)
  - **License Details** (license number, class, restrictions, endorsements, issue/expiration dates)
  - **Address** (street, city, state, zip, country)
  - **Other Fields** (any jurisdiction-specific or unrecognized fields)
- Each field displayed as a label/value pair (label in secondary text color, value in primary)
- Expired licenses should show the expiration date in red with a small "Expired" badge
- "Scan Another" button fixed at the bottom (prominent, primary style)
- No share button, no copy button, no export — keep it minimal for v1

### Visual Design

- Clean, modern aesthetic — system background colors, SF Symbols where appropriate
- Support Light and Dark mode (use semantic colors throughout)
- Support Dynamic Type for accessibility
- Accent color: a muted blue (system blue is fine for v1)

---

## Privacy & App Store

### Privacy

- Camera permission is the only permission required
- Include a clear, concise `NSCameraUsageDescription`: "This app uses the camera to scan the barcode on your driver's license."
- No data leaves the device. Ever. No analytics SDKs, no crash reporting that transmits data
- The App Store privacy label should be: **Data Not Collected**

### App Store Metadata

- **App Name**: DL Scanner (or similar — keep it short)
- **Category**: Utilities
- **Age Rating**: 4+
- **App Store description** should clearly state:
  - What it does (scans and displays DL barcode data)
  - What it doesn't do (no data storage, no transmission, no tracking)
  - That it supports all U.S. state driver's licenses following the AAMVA standard

---

## Project Structure

```
DLScanner/
├── DLScannerApp.swift              # App entry point
├── Models/
│   ├── AAMVAParser.swift           # AAMVA PDF417 payload parser
│   ├── DriversLicense.swift        # Parsed license data model (struct)
│   └── AAMVAFieldDefinitions.swift # Element ID → display label mappings, value decoders
├── Views/
│   ├── ScannerView.swift           # Camera preview + barcode detection UI
│   ├── ScannerOverlayView.swift    # Guide frame, instructions, torch toggle
│   ├── ResultsView.swift           # Parsed data display
│   └── FieldRowView.swift          # Reusable label/value row component
├── Camera/
│   ├── CameraManager.swift         # AVCaptureSession setup and lifecycle
│   └── BarcodeDetector.swift       # Vision framework barcode detection
├── Extensions/
│   └── Date+Formatting.swift       # AAMVA date parsing utilities
└── Resources/
    └── Assets.xcassets
```

---

## Testing

### Unit Tests

- **AAMVAParser tests**: Feed known raw PDF417 payloads (varying AAMVA versions, states) and assert correct field extraction
  - Test versions 1, 3, 5, 8, 10 at minimum (encoding rules vary)
  - Test edge cases: missing optional fields, unusual characters in names (hyphens, apostrophes, accented characters), multi-line addresses
  - Test date parsing for various formats across versions
  - Test sex/eye color/height decoding
- **Field mapping tests**: Verify all known element IDs map to correct display labels

### Manual / Integration Tests

- Scan licenses from at least 5 different U.S. states to verify parser compatibility
- Verify behavior with non-DL PDF417 barcodes (should show an error/message, not crash)
- Verify camera works in various lighting conditions
- Verify VoiceOver accessibility on both screens

---

## Out of Scope (v1)

- Scan history or saved scans
- Share/export/copy functionality
- Non-U.S. license support (Canadian DLs also use AAMVA but have differences)
- Photo capture of the license itself
- Any form of ID verification or validation
- iPad-specific layout (it'll work, but no iPad-optimized layout for v1)
- Widgets, App Intents, or Shortcuts integration

---

## Open Questions

1. **App name**: "DL Scanner" is functional but generic. Worth brainstorming alternatives before submission.
2. **Sample payloads for testing**: We'll need to source or construct representative PDF417 payloads for different AAMVA versions and states. Consider including a few hardcoded test fixtures in the test target.
3. **Non-DL barcode handling**: When the scanner picks up a non-AAMVA PDF417 barcode (e.g., shipping label), should it show "Not a driver's license" or silently ignore and keep scanning?
