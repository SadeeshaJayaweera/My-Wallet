import Foundation

/// Extracts bank reference IDs, RRNs, UTRs, and approval codes.
public struct ReferenceExtractor: Sendable {
    private static let regex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"(?i)(?:ref(?:\s*no\.?)?|rrn|utr|txn\s*id|approval\s*code)"# +
            #"\s*[:#\-]?\s*([A-Z0-9]{5,24})\b"#
    )

    public init() {}

    /// Extracts a reference identifier if present.
    public func extractReferenceID(from text: String) -> String? {
        guard let regex = Self.regex else { return nil }
        let nsRange = NSRange(text.startIndex ..< text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, range: nsRange),
              let range = Range(match.range(at: 1), in: text)
        else {
            return nil
        }
        return String(text[range])
    }
}
