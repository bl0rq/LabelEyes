import Foundation

struct LabelComposer {
    // Tuned for ~1-inch label media (24mm tape): concise lines, high legibility.
    func compose(from label: FastenerLabel, maxLineLength: Int = 16, maxLines: Int = 5) -> ComposedLabel {
        var lines: [String] = []

        if let item = label.itemName {
            lines.append(compact(item, maxLineLength))
        }

        var sizeParts: [String] = []
        if let diameter = label.diameterOrGauge { sizeParts.append(diameter) }
        if let thread = label.thread { sizeParts.append(thread) }
        if let length = label.length { sizeParts.append(length.uppercased()) }
        if !sizeParts.isEmpty {
            lines.append(compact(sizeParts.joined(separator: " "), maxLineLength))
        }

        if let drive = label.driveOrHead {
            lines.append(compact(drive, maxLineLength))
        }

        if let finish = label.materialOrFinish {
            lines.append(compact(finish, maxLineLength))
        }

        var lastLineBits: [String] = []
        if let qty = label.quantity { lastLineBits.append("QTY \(qty)") }
        if let sku = label.sku { lastLineBits.append("SKU \(sku)") }
        if !lastLineBits.isEmpty {
            lines.append(compact(lastLineBits.joined(separator: "  "), maxLineLength))
        }

        if lines.isEmpty {
            lines = [compact("UNPARSED", maxLineLength)]
        }

        lines = Array(lines.prefix(maxLines)).map { $0.uppercased() }
        return ComposedLabel(lines: lines)
    }

    private func compact(_ text: String, _ maxLength: Int) -> String {
        let normalized = text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.count <= maxLength {
            return normalized
        }
        let end = normalized.index(normalized.startIndex, offsetBy: maxLength)
        return String(normalized[..<end])
    }
}