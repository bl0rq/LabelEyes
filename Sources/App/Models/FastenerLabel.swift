import Foundation

struct FastenerLabel: Identifiable, Equatable {
    let id = UUID()
    var store: String?
    var brand: String?
    var itemName: String?
    var diameterOrGauge: String?
    var thread: String?
    var length: String?
    var driveOrHead: String?
    var materialOrFinish: String?
    var quantity: Int?
    var sku: String?
    var upc: String?
    var rawOCR: String

    static let empty = FastenerLabel(rawOCR: "")
}

struct ComposedLabel {
    var lines: [String]

    var plainText: String {
        lines.joined(separator: "\n")
    }
}

enum AppError: LocalizedError {
    case cameraUnavailable
    case ocrNoText
    case printerNotReady
    case notImplemented(String)

    var errorDescription: String? {
        switch self {
        case .cameraUnavailable:
            return "Camera is unavailable on this device."
        case .ocrNoText:
            return "No readable text was detected."
        case .printerNotReady:
            return "Printer is not connected or ready."
        case .notImplemented(let message):
            return message
        }
    }
}