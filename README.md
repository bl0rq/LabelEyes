# LabelEyes

LabelEyes is an iOS app scaffold for scanning screw/fastener package labels, parsing the useful fields, and printing compact bin labels to a Bluetooth-connected Brother P-touch printer.

## What is implemented

- SwiftUI iOS app architecture
- Camera/photo capture via `UIImagePickerController`
- OCR using `Vision` (`VNRecognizeTextRequest`)
- Fastener-focused parsing:
  - gauge / diameter
  - length
  - thread / pitch
  - drive / head
  - material / finish
  - quantity
  - UPC and SKU candidates
  - store hint (`Home Depot` / `Lowe's`)
- 1-inch label text layout composer
- Print abstraction:
  - `MockLabelPrinter` (works now)
  - `BrotherPtouchPrinter` skeleton (Bluetooth discovery + SDK integration point)

## Generate an Xcode project

This repo uses XcodeGen so the project file can be generated locally on macOS.

1. Install XcodeGen:
   - `brew install xcodegen`
2. From repo root run:
   - `xcodegen generate`
3. Open `LabelEyes.xcodeproj` in Xcode.
4. Build and run on an iPhone (camera + Bluetooth testing requires device).

## Brother P-touch integration

`BrotherPtouchPrinter` is intentionally a thin adapter shell. To print for real:

1. Add the Brother iOS SDK to the Xcode project (SPM/CocoaPods/manual framework).
2. Replace the `notImplemented` section in `BrotherPtouchPrinter.print(...)`.
3. Map `composed.plainText` or a rendered image into the SDK print API.

## Notes on 1-inch labels

The composer enforces short line widths and uppercases output for high legibility on narrow media. You can tune widths/line count in:

- `Sources/App/Services/LabelComposer.swift`