import Foundation

/// Semantic direction of a financial transaction.
public enum TransactionKind: String, CaseIterable, Codable, Sendable {
    /// Outflow expense.
    case expense
    /// Inflow income.
    case income
    /// Transfer between two owned accounts.
    case transfer
}

/// Pure-Swift value snapshot of a financial transaction.
public struct TransactionSnapshot: Identifiable, Hashable, Codable, Sendable {
    /// Stable unique identifier.
    public let id: UUID
    /// Transaction flow direction.
    public var kind: TransactionKind
    /// Monetary amount stored as `Money` (`Decimal` + `CurrencyCode`).
    public var money: Money
    /// Source or primary account identifier.
    public var accountID: UUID
    /// Destination account identifier for transfers.
    public var destinationAccountID: UUID?
    /// Optional category identifier.
    public var categoryID: UUID?
    /// Associated tag identifiers.
    public var tagIDs: [UUID]
    /// Merchant or payee name.
    public var merchant: String
    /// Optional user note.
    public var note: String
    /// Transaction timestamp.
    public var occurredAt: Date
    /// Optional bank reference identifier used for deduplication.
    public var referenceID: String?
    /// Whether the transaction needs user review.
    public var needsReview: Bool
    /// Creation timestamp.
    public var createdAt: Date

    /// Creates a transaction snapshot.
    public init(
        id: UUID = UUID(),
        kind: TransactionKind,
        money: Money,
        accountID: UUID,
        destinationAccountID: UUID? = nil,
        categoryID: UUID? = nil,
        tagIDs: [UUID] = [],
        merchant: String = "",
        note: String = "",
        occurredAt: Date = Date(),
        referenceID: String? = nil,
        needsReview: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.kind = kind
        self.money = money
        self.accountID = accountID
        self.destinationAccountID = destinationAccountID
        self.categoryID = categoryID
        self.tagIDs = tagIDs
        self.merchant = merchant
        self.note = note
        self.occurredAt = occurredAt
        self.referenceID = referenceID
        self.needsReview = needsReview
        self.createdAt = createdAt
    }
}
