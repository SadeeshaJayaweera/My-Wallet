import Foundation

/// A single category allocation within a split transaction.
public struct SplitLine: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let categoryID: UUID
    public let amount: Decimal
    public let note: String

    public init(
        id: UUID = UUID(),
        categoryID: UUID,
        amount: Decimal,
        note: String = ""
    ) {
        self.id = id
        self.categoryID = categoryID
        self.amount = amount
        self.note = note
    }
}

/// Validates that split transaction allocations sum exactly to the parent transaction amount.
public struct SplitTransactionAllocator: Sendable {
    public init() {}

    /// Returns `true` when all split amounts are positive and sum exactly to `total`.
    public func isValid(splits: [SplitLine], total: Decimal) -> Bool {
        guard !splits.isEmpty, total > 0, splits.allSatisfy({ $0.amount > 0 }) else { return false }
        let sum = splits.reduce(Decimal.zero) { $0 + $1.amount }
        return sum == total
    }
}
