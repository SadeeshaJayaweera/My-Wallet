import Foundation

/// Lifecycle state of a financial transaction.
public enum TransactionStatus: String, CaseIterable, Codable, Sendable {
    case pending
    case confirmed
    case reversed
}

/// Preserves original currency conversion metadata attached to a transaction.
public struct CurrencyConversionMetadata: Hashable, Codable, Sendable {
    public let originalAmount: Decimal
    public let originalCurrency: CurrencyCode
    public let exchangeRate: Decimal
    public let rateDate: Date

    public init(
        originalAmount: Decimal,
        originalCurrency: CurrencyCode,
        exchangeRate: Decimal,
        rateDate: Date = Date()
    ) {
        self.originalAmount = originalAmount
        self.originalCurrency = originalCurrency
        self.exchangeRate = exchangeRate
        self.rateDate = rateDate
    }

    /// Converts the original amount using the recorded transaction-date rate.
    public var convertedAmount: Decimal {
        originalAmount * exchangeRate
    }
}

/// Represents a single category allocation within a split transaction.
public struct SplitAllocation: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let categoryID: UUID?
    public let amount: Decimal
    public let note: String

    public init(
        id: UUID = UUID(),
        categoryID: UUID? = nil,
        amount: Decimal,
        note: String = ""
    ) {
        self.id = id
        self.categoryID = categoryID
        self.amount = amount
        self.note = note
    }
}

/// Domain invariant violations raised by financial validation rules.
public enum FinancialInvariantError: Error, Equatable, Sendable {
    case splitTotalMismatch(expected: Decimal, actual: Decimal)
    case nonPositiveSplitAmount
    case transferMissingDestination
    case transferSameAccount
    case negativeTransactionAmount
    case invalidExchangeRate
}

/// Reusable, deterministic domain rules protecting financial correctness.
public enum FinancialInvariants {
    /// Validates that split allocations are strictly positive and sum exactly to `parentAmount`.
    public static func validateSplits(
        parentAmount: Decimal,
        allocations: [SplitAllocation]
    ) throws {
        guard !allocations.isEmpty else { return }
        var total = Decimal.zero
        for allocation in allocations {
            guard allocation.amount > 0 else {
                throw FinancialInvariantError.nonPositiveSplitAmount
            }
            total += allocation.amount
        }
        guard total == parentAmount else {
            throw FinancialInvariantError.splitTotalMismatch(expected: parentAmount, actual: total)
        }
    }

    /// Validates that transfers have distinct source and destination accounts.
    public static func validateTransfer(
        accountID: UUID,
        destinationAccountID: UUID?
    ) throws {
        guard let destinationAccountID else {
            throw FinancialInvariantError.transferMissingDestination
        }
        guard destinationAccountID != accountID else {
            throw FinancialInvariantError.transferSameAccount
        }
    }

    /// Validates that a transaction amount is strictly positive and any FX rate is positive.
    public static func validateAmount(
        _ amount: Decimal,
        conversion: CurrencyConversionMetadata? = nil
    ) throws {
        guard amount > 0 else {
            throw FinancialInvariantError.negativeTransactionAmount
        }
        if let conversion, conversion.exchangeRate <= 0 {
            throw FinancialInvariantError.invalidExchangeRate
        }
    }

    /// Checks whether a transaction is already present using reference ID or ID match.
    public static func isDuplicate(
        candidate: TransactionSnapshot,
        existing: [TransactionSnapshot]
    ) -> Bool {
        if existing.contains(where: { $0.id == candidate.id }) {
            return true
        }
        guard let ref = candidate.referenceID?.trimmingCharacters(in: .whitespacesAndNewlines),
              !ref.isEmpty
        else {
            return false
        }
        return existing.contains {
            $0.referenceID == ref
                && $0.money.amount == candidate.money.amount
                && $0.money.currency == candidate.money.currency
        }
    }

    /// Produces an auditable reconciliation adjustment transaction for a balance discrepancy.
    public static func makeReconciliationAdjustment(
        account: AccountSnapshot,
        expectedBalance: Decimal,
        actualBalance: Decimal,
        note: String = "Balance reconciliation adjustment"
    ) -> TransactionSnapshot? {
        let difference = actualBalance - expectedBalance
        guard difference != 0 else { return nil }
        let kind: TransactionKind = difference > 0 ? .income : .expense
        return TransactionSnapshot(
            kind: kind,
            money: Money(amount: abs(difference), currency: account.currency),
            accountID: account.id,
            merchant: "Reconciliation",
            note: note
        )
    }
}
