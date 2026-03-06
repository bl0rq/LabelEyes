import Foundation

struct FastenerParser {
    func parse(ocrText: String) -> FastenerLabel {
        let normalized = ocrText.replacingOccurrences(of: "\r", with: "\n")
        let lower = normalized.lowercased()

        var label = FastenerLabel(rawOCR: normalized)
        label.store = detectStore(in: lower)
        label.quantity = parseQuantity(in: lower)
        label.upc = match(in: normalized, pattern: "\\b\\d{12}\\b")
        label.sku = parseSKU(in: normalized)
        label.length = parseLength(in: lower)
        label.diameterOrGauge = parseDiameterOrGauge(in: lower)
        label.thread = parseThread(in: lower)
        label.driveOrHead = parseDriveOrHead(in: lower)
        label.materialOrFinish = parseMaterialOrFinish(in: lower)
        label.brand = parseBrand(in: normalized)
        label.itemName = parseItemName(in: lower)

        return label
    }

    private func detectStore(in lower: String) -> String? {
        if lower.contains("home depot") || lower.contains("hdx") {
            return "Home Depot"
        }
        if lower.contains("lowe") || lower.contains("project source") {
            return "Lowe's"
        }
        return nil
    }

    private func parseQuantity(in lower: String) -> Int? {
        if let qtyString = match(in: lower, pattern: "(qty|count|ct)\\s*[:x-]?\\s*(\\d{1,4})", captureGroup: 2) {
            return Int(qtyString)
        }
        if let atEnd = match(in: lower, pattern: "\\b(\\d{1,4})\\s*(pack|pcs|pieces|ct)\\b", captureGroup: 1) {
            return Int(atEnd)
        }
        return nil
    }

    private func parseLength(in lower: String) -> String? {
        let patterns = [
            "\\b(\\d{1,2}(?:\\.\\d+)?\\s*(?:in|inch|inches|\"))\\b",
            "\\b(\\d+\\/\\d+\\s*(?:in|\"))\\b"
        ]
        for pattern in patterns {
            if let value = match(in: lower, pattern: pattern, captureGroup: 1) {
                return normalizeWhitespace(value)
            }
        }
        return nil
    }

    private func parseDiameterOrGauge(in lower: String) -> String? {
        let patterns = [
            "\\b(#\\d{1,2})\\b",
            "\\b(\\d+\\/\\d+|\\d+\\.?\\d*)\\s*(?:in|\")?\\s*(?:diameter|dia)?\\b"
        ]
        for pattern in patterns {
            if let value = match(in: lower, pattern: pattern, captureGroup: 1) {
                return normalizeWhitespace(value).uppercased()
            }
        }
        return nil
    }

    private func parseThread(in lower: String) -> String? {
        let patterns = [
            "\\b(\\d+\\s*[-x]\\s*\\d+)\\b",
            "\\b(\\d{1,3}\\s*tpi)\\b",
            "\\b(coarse|fine|self\\s*tapping|wood\\s*screw)\\b"
        ]
        for pattern in patterns {
            if let value = match(in: lower, pattern: pattern, captureGroup: 1) {
                return normalizeWhitespace(value).uppercased()
            }
        }
        return nil
    }

    private func parseDriveOrHead(in lower: String) -> String? {
        let terms = ["phillips", "star", "torx", "square", "hex", "flat head", "pan head", "round head"]
        return terms.first(where: { lower.contains($0) })?.uppercased()
    }

    private func parseMaterialOrFinish(in lower: String) -> String? {
        let terms = ["stainless steel", "zinc", "galvanized", "black oxide", "brass", "ceramic coated"]
        return terms.first(where: { lower.contains($0) })?.uppercased()
    }

    private func parseBrand(in text: String) -> String? {
        let known = ["Everbilt", "Hillman", "Grip-Rite", "SPAX", "Simpson Strong-Tie", "Project Source"]
        return known.first(where: { text.localizedCaseInsensitiveContains($0) })
    }

    private func parseItemName(in lower: String) -> String? {
        let names = ["wood screw", "deck screw", "sheet metal screw", "machine screw", "lag screw", "bolt", "nut", "washer"]
        return names.first(where: { lower.contains($0) })?.uppercased()
    }

    private func parseSKU(in text: String) -> String? {
        if let sku = match(in: text, pattern: "(?i)sku\\s*[:#-]?\\s*([A-Z0-9-]{4,20})", captureGroup: 1) {
            return sku
        }
        return match(in: text, pattern: "\\b\\d{6,10}\\b")
    }

    private func match(in text: String, pattern: String, captureGroup: Int = 0) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }
        let range = NSRange(text.startIndex..., in: text)
        guard let result = regex.firstMatch(in: text, range: range),
              let foundRange = Range(result.range(at: captureGroup), in: text) else {
            return nil
        }
        return String(text[foundRange])
    }

    private func normalizeWhitespace(_ value: String) -> String {
        value.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}