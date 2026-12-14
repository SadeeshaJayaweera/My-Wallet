import Foundation

/// Frequency at which a recurring transaction rule fires.
public enum RecurringFrequency: String, Codable, CaseIterable, Sendable {
    case daily
    case weekly
    case biweekly
    case monthly
    case yearly
}

/// Value-type snapshot of a recurring transaction or subscription rule.
public struct RecurringRuleSnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var title: String
    public var amount: Money
    public var kind: TransactionKind
    public var frequency: RecurringFrequency
    public var nextDueDate: Date
    public var accountID: UUID
    public var categoryID: UUID?
    public var isActive: Bool

    /// Creates a recurring rule snapshot.
    public init(
        id: UUID = UUID(),
        title: String,
        amount: Money,
        kind: TransactionKind,
        frequency: RecurringFrequency,
        nextDueDate: Date,
        accountID: UUID,
        categoryID: UUID? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.kind = kind
        self.frequency = frequency
        self.nextDueDate = nextDueDate
        self.accountID = accountID
        self.categoryID = categoryID
        self.isActive = isActive
    }
}
