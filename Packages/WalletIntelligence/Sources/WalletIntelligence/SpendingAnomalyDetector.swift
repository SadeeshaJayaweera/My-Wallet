import Foundation

/// Detected spending anomaly signal with human-readable explanation.
public struct SpendingAnomaly: Identifiable, Sendable, Equatable {
    public enum Kind: String, Sendable, Equatable {
        case unusuallyLargeTransaction
        case categorySpike
        case possibleDuplicate
    }

    public let id: UUID
    public let kind: Kind
    public let transactionID: UUID?
    public let amount: Decimal
    public let explanation: String

    public init(
        id: UUID = UUID(),
        kind: Kind,
        transactionID: UUID? = nil,
        amount: Decimal,
        explanation: String
    ) {
        self.id = id
        self.kind = kind
        self.transactionID = transactionID
        self.amount = amount
        self.explanation = explanation
    }
}

/// Minimal transaction record consumed by `WalletIntelligence` (zero SwiftData/UI coupling).
public struct IntelligenceTransactionRecord: Identifiable, Sendable, Equatable {
    public let id: UUID
    public let merchant: String
    public let category: String
    public let amount: Decimal
    public let occurredAt: Date
    public let isExpense: Bool

    public init(
        id: UUID = UUID(),
        merchant: String,
        category: String,
        amount: Decimal,
        occurredAt: Date,
        isExpense: Bool = true
    ) {
        self.id = id
        self.merchant = merchant
        self.category = category
        self.amount = amount
        self.occurredAt = occurredAt
        self.isExpense = isExpense
    }
}

/// Detects unusually large transactions and possible duplicates from historical baselines.
public struct SpendingAnomalyDetector: Sendable {
    public let largeTransactionMultiplier: Decimal

    public init(largeTransactionMultiplier: Decimal = 2.5) {
        self.largeTransactionMultiplier = max(1.5, largeTransactionMultiplier)
    }

    /// Analyzes `records` against their own mean baseline and flags outliers/duplicates.
    public func detect(in records: [IntelligenceTransactionRecord]) -> [SpendingAnomaly] {
        let expenses = records.filter { $0.isExpense && $0.amount > 0 }
        guard expenses.count >= 3 else { return [] }

        let total = expenses.reduce(Decimal.zero) { $0 + $1.amount }
        let average = total / Decimal(expenses.count)
        let threshold = average * largeTransactionMultiplier

        var anomalies: [SpendingAnomaly] = []
        for record in expenses where record.amount > threshold {
            anomalies.append(
                SpendingAnomaly(
                    kind: .unusuallyLargeTransaction,
                    transactionID: record.id,
                    amount: record.amount,
                    explanation: "Amount exceeds \(largeTransactionMultiplier)x average spend."
                )
            )
        }

        for firstIndex in 0 ..< expenses.count {
            for secondIndex in (firstIndex + 1) ..< expenses.count {
                let first = expenses[firstIndex]
                let second = expenses[secondIndex]
                let timeDelta = abs(first.occurredAt.timeIntervalSince(second.occurredAt))
                let sameMerchant = !first.merchant.isEmpty
                    && first.merchant.caseInsensitiveCompare(second.merchant) == .orderedSame
                if first.amount == second.amount, sameMerchant, timeDelta <= 300 {
                    anomalies.append(
                        SpendingAnomaly(
                            kind: .possibleDuplicate,
                            transactionID: second.id,
                            amount: second.amount,
                            explanation: "Same merchant and amount within 5 minutes."
                        )
                    )
                }
            }
        }
        return anomalies
    }
}
