import Foundation

/// Evaluates recurring transaction rules and computes next due dates.
public struct RecurringRuleEngine: Sendable {
    public init() {}

    /// Computes the next occurrence date after `date` for a given frequency.
    public func nextOccurrence(
        after date: Date,
        frequency: RecurringFrequency,
        calendar: Calendar = .current
    ) -> Date {
        switch frequency {
        case .daily:
            calendar.date(byAdding: .day, value: 1, to: date) ?? date
        case .weekly:
            calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date
        case .biweekly:
            calendar.date(byAdding: .weekOfYear, value: 2, to: date) ?? date
        case .monthly:
            calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .yearly:
            calendar.date(byAdding: .year, value: 1, to: date) ?? date
        }
    }

    /// Returns active recurring rules that are due on or before `asOf`.
    public func dueRules(
        from rules: [RecurringRuleSnapshot],
        asOf date: Date
    ) -> [RecurringRuleSnapshot] {
        rules.filter { $0.isActive && $0.nextDueDate <= date }
    }
}

/// Candidate subscription detected from repeated expense transactions.
public struct SubscriptionCandidate: Identifiable, Sendable, Equatable {
    public var id: String { "\(merchant):\(amount)" }
    public let merchant: String
    public let amount: Decimal
    public let occurrences: Int

    public init(merchant: String, amount: Decimal, occurrences: Int) {
        self.merchant = merchant
        self.amount = amount
        self.occurrences = occurrences
    }
}

/// Detects likely recurring subscriptions from repeated merchant+amount pairs.
public struct SubscriptionDetector: Sendable {
    public init() {}

    /// Detects merchants with at least `minimumOccurrences` matching expense amounts.
    public func detect(
        in transactions: [TransactionSnapshot],
        minimumOccurrences: Int = 2
    ) -> [SubscriptionCandidate] {
        struct Key: Hashable {
            let merchant: String
            let amount: Decimal
        }

        var counts: [Key: Int] = [:]
        for tx in transactions where tx.kind == .expense {
            let merchant = tx.merchant.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !merchant.isEmpty else { continue }
            let key = Key(merchant: merchant, amount: tx.money.amount)
            counts[key, default: 0] += 1
        }

        return counts
            .filter { $0.value >= minimumOccurrences }
            .map {
                SubscriptionCandidate(
                    merchant: $0.key.merchant,
                    amount: $0.key.amount,
                    occurrences: $0.value
                )
            }
            .sorted { $0.occurrences > $1.occurrences }
    }
}
