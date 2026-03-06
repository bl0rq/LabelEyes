import CoreBluetooth
import Foundation

protocol LabelPrinter {
    var displayName: String { get }
    var isReady: Bool { get }
    func print(_ composed: ComposedLabel) async throws
}

final class PrinterRegistry {
    static let shared = PrinterRegistry()

    let mockPrinter = MockLabelPrinter()
    let brotherPrinter = BrotherPtouchPrinter()

    var defaultPrinter: LabelPrinter {
        mockPrinter
    }
}