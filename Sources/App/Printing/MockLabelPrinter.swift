import Foundation

final class MockLabelPrinter: LabelPrinter {
    let displayName = "Mock Printer"
    var isReady: Bool { true }

    func print(_ composed: ComposedLabel) async throws {
        try await Task.sleep(nanoseconds: 450_000_000)
        // Intentionally no-op: this allows UI and workflow testing without hardware.
        print("[Mock Print]\\n\(composed.plainText)")
    }
}