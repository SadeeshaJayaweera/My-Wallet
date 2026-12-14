import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for an expense, income, or transfer transaction.
@Model
public final class TransactionModel {
    @Attribute(.unique) public var id: UUID
    public var kindRaw: String
    public var amount: Decimal
    public var currencyCode: String
    public var accountID: UUID
    public var destinationAccountID: UUID?
    public var categoryID: UUID?
    public var tagIDs: [UUID]
    public var merchant: String
    public var note: String
    public var occurredAt: Date
    public var referenceID: String?
    public var needsReview: Bool
    public var createdAt: Date

    /// Creates a SwiftData transaction model.
    public init(
        id: UUID = UUID(),
        kindRaw: String,
        amount: Decimal,
        currencyCode: String,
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
        self.kindRaw = kindRaw
        self.amount = amount
        self.currencyCode = currencyCode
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

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> TransactionSnapshot {
        let kind = TransactionKind(rawValue: kindRaw) ?? .expense
        let currency = (try? CurrencyCode(currencyCode)) ?? .lkr
        return TransactionSnapshot(
            id: id,
            kind: kind,
            money: Money(amount: amount, currency: currency),
            accountID: accountID,
            destinationAccountID: destinationAccountID,
            categoryID: categoryID,
            tagIDs: tagIDs,
            merchant: merchant,
            note: note,
            occurredAt: occurredAt,
            referenceID: referenceID,
            needsReview: needsReview,
            createdAt: createdAt
        )
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: TransactionSnapshot) {
        kindRaw = snapshot.kind.rawValue
        amount = snapshot.money.amount
        currencyCode = snapshot.money.currency.rawValue
        accountID = snapshot.accountID
        destinationAccountID = snapshot.destinationAccountID
        categoryID = snapshot.categoryID
        tagIDs = snapshot.tagIDs
        merchant = snapshot.merchant
        note = snapshot.note
        occurredAt = snapshot.occurredAt
        referenceID = snapshot.referenceID
        needsReview = snapshot.needsReview
        createdAt = snapshot.createdAt
    }
}
