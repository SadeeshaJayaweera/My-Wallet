import Foundation

/// Extracts the last 4 digits of an account or card number, discarding any longer digit sequences.
public struct AccountHintExtractor: Sendable {
    private static let regex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"(?i)(?:acct|account|card|ending|no\.?|x+|\*+)"# +
            #"\s*[:#\-]?\s*(?:x+|\*+|\.{2,})?(\d{4})\b"#
    )

    public init() {}

    /// Extracts the last 4 digits from normalized text, or `nil` if none found.
    public func extractLast4(from text: String) -> String? {
        guard let regex = Self.regex else { return nil }
        let nsRange = NSRange(text.startIndex ..< text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, range: nsRange),
              let range = Range(match.range(at: 1), in: text)
        else {
            return nil
        }
        return String(text[range].suffix(4))
    }
}
