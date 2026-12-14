import Foundation

/// Extracts available or closing balance from normalized SMS text.
public struct BalanceExtractor: Sendable {
    private let amountExtractor: AmountExtractor

    private static let balancePrefixRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"(?i)(?:avl\.?\s*bal(?:ance)?|available\s+balance|"# +
            #"closing\s+balance|current\s+balance|\bbal(?:ance)?)\s*[:\-]?\s*(.+)"#
    )

    public init(amountExtractor: AmountExtractor = AmountExtractor()) {
        self.amountExtractor = amountExtractor
    }

    /// Extracts the balance amount if a balance phrase is present.
    public func extractBalance(from text: String) -> ParsedField<ParserMoney>? {
        guard let regex = Self.balancePrefixRegex else { return nil }
        let nsRange = NSRange(text.startIndex ..< text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, range: nsRange),
              let tailRange = Range(match.range(at: 1), in: text)
        else {
            return nil
        }
        let tail = String(text[tailRange])
        return amountExtractor.extractPrimaryAmount(from: tail)
    }
}
