import Foundation

/// Detects whether a transaction is a debit, credit, or unknown.
public struct DirectionDetector: Sendable {
    private let debitSignals = [
        "debited", "spent", "purchase", "withdrawn", "paid",
        "charged", "sent", "standing order", "direct debit", "pos"
    ]

    private let creditSignals = [
        "credited", "received", "deposited", "refund", "reversal",
        "reversed", "cashback credited"
    ]

    public init() {}

    /// Detects transaction direction from lowercased normalized text.
    public func detect(lowercasedBody: String) -> TransactionDirection {
        let debitIndex = earliestIndex(of: debitSignals, in: lowercasedBody)
        let creditIndex = earliestIndex(of: creditSignals, in: lowercasedBody)

        switch (debitIndex, creditIndex) {
        case let (.some(dIdx), .some(cIdx)):
            return dIdx <= cIdx ? .debit : .credit
        case (.some, .none):
            return .debit
        case (.none, .some):
            return .credit
        case (.none, .none):
            return .unknown
        }
    }

    private func earliestIndex(of keywords: [String], in text: String) -> String.Index? {
        keywords.compactMap { text.range(of: $0)?.lowerBound }.min()
    }
}
