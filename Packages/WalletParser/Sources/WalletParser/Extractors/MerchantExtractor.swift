import Foundation

/// Extracts and cleans merchant or counterparty names from normalized SMS text.
public struct MerchantExtractor: Sendable {
    private static let aliases: [String: String] = [
        "AMZN": "Amazon",
        "AMAZON": "Amazon",
        "UBER": "Uber",
        "PICKME": "PickMe",
        "KEELLS": "Keells Super",
        "CARGILLS": "Cargills Food City"
    ]

    private static let markerRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"(?i)(?:\bat\b|\bto\b|\bfrom\b|info\s*:|desc\s*:)"# +
            #"\s*([A-Za-z0-9][A-Za-z0-9\s&\.\-\/]{1,40})"#
    )

    public init() {}

    /// Extracts and normalizes a merchant name, or returns `nil` if confidence is low.
    public func extractMerchant(from text: String) -> String? {
        guard let regex = Self.markerRegex else { return nil }
        let nsRange = NSRange(text.startIndex ..< text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, range: nsRange),
              let range = Range(match.range(at: 1), in: text)
        else {
            return nil
        }

        let raw = String(text[range])
        return cleanMerchant(raw)
    }

    private func cleanMerchant(_ raw: String) -> String? {
        let stopMarkers = [" on ", " avl ", " bal ", " ref ", " rrn ", " utr "]
        var trimmed = raw
        let lower = raw.lowercased()
        for marker in stopMarkers {
            if let idx = lower.range(of: marker)?.lowerBound {
                let offset = lower.distance(from: lower.startIndex, to: idx)
                let cutIndex = trimmed.index(trimmed.startIndex, offsetBy: offset)
                trimmed = String(trimmed[..<cutIndex])
            }
        }

        let cleaned = trimmed
            .replacingOccurrences(of: "UPI/", with: "")
            .replacingOccurrences(of: "POS ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))

        guard cleaned.count >= 2 else { return nil }

        let upper = cleaned.uppercased()
        for (key, alias) in Self.aliases where upper.contains(key) {
            return alias
        }

        return cleaned.capitalized
    }
}
