import SwiftUI
import UIKit

@MainActor
final class ScanViewModel: ObservableObject {
    @Published var capturedImage: UIImage?
    @Published var ocrText: String = ""
    @Published var parsed = FastenerLabel.empty
    @Published var composed = ComposedLabel(lines: [])
    @Published var isWorking = false
    @Published var statusMessage = "Ready"
    @Published var errorMessage: String?

    private let ocr = TextRecognitionService()
    private let parser = FastenerParser()
    private let composer = LabelComposer()
    private let printer: LabelPrinter = PrinterRegistry.shared.defaultPrinter

    func processCapturedImage(_ image: UIImage) {
        capturedImage = image
        Task {
            await runOCRAndParse(image)
        }
    }

    func printLabel() {
        Task {
            isWorking = true
            defer { isWorking = false }
            do {
                try await printer.print(composed)
                statusMessage = "Printed on \(printer.displayName)."
            } catch {
                errorMessage = error.localizedDescription
                statusMessage = "Print failed"
            }
        }
    }

    func refreshComposedLabel() {
        composed = composer.compose(from: parsed)
    }

    private func runOCRAndParse(_ image: UIImage) async {
        isWorking = true
        errorMessage = nil
        statusMessage = "Reading label..."
        defer { isWorking = false }

        do {
            let text = try await ocr.recognizeText(from: image)
            ocrText = text
            parsed = parser.parse(ocrText: text)
            refreshComposedLabel()
            statusMessage = "Parsed. Review then print."
        } catch {
            statusMessage = "Scan failed"
            errorMessage = error.localizedDescription
        }
    }
}