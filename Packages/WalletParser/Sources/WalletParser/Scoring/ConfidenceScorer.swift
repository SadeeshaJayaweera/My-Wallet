import Foundation

/// Computes a `0.0...1.0` confidence score for a parsed transaction.
public struct ConfidenceScorer: Sendable {
    /// Minimum confidence required to auto-accept without user review.
    public static let autoAcceptThreshold = 0.80

    /// Signals used to compute a transaction confidence score.
    public struct Signals: Sendable {
        public let hasAmount: Bool
        public let direction: TransactionDirection
        public let hasMerchant: Bool
        public let hasAccountLast4: Bool
        public let hasReferenceID: Bool
        public let matchedTemplate: Bool

        public init(
            hasAmount: Bool,
            direction: TransactionDirection,
            hasMerchant: Bool,
            hasAccountLast4: Bool,
            hasReferenceID: Bool,
            matchedTemplate: Bool
        ) {
            self.hasAmount = hasAmount
            self.direction = direction
            self.hasMerchant = hasMerchant
            self.hasAccountLast4 = hasAccountLast4
            self.hasReferenceID = hasReferenceID
            self.matchedTemplate = matchedTemplate
        }
    }

    public init() {}

    /// Scores extracted fields based on completeness and template/reference signals.
    public func score(_ signals: Signals) -> Double {
        guard signals.hasAmount else { return 0.0 }

        var total = 0.45
        if signals.direction != .unknown { total += 0.25 }
        if signals.hasMerchant { total += 0.10 }
        if signals.hasAccountLast4 { total += 0.08 }
        if signals.hasReferenceID { total += 0.07 }
        if signals.matchedTemplate { total += 0.05 }

        return min(1.0, total)
    }
}
