import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for a recurring transaction or subscription rule.
@Model
public final class RecurringRuleModel {
    @Attribute(.unique) public var id: UUID
    public var title: String
    public var amount: Decimal
    public var currencyCode: String
    public var kindRaw: String
    public var frequencyRaw: String
    public var nextDueDate: Date
    public var accountID: UUID
    public var categoryID: UUID?
    public var isActive: Bool

    /// Creates a SwiftData recurring rule model.
    public init(
        id: UUID = UUID(),
        title: String,
        amount: Decimal,
        currencyCode: String,
        kindRaw: String,
        frequencyRaw: String,
        nextDueDate: Date,
        accountID: UUID,
        categoryID: UUID? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.currencyCode = currencyCode
        self.kindRaw = kindRaw
        self.frequencyRaw = frequencyRaw
        self.nextDueDate = nextDueDate
        self.accountID = accountID
        self.categoryID = categoryID
        self.isActive = isActive
    }

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> RecurringRuleSnapshot {
        let currency = (try? CurrencyCode(currencyCode)) ?? .lkr
        let kind = TransactionKind(rawValue: kindRaw) ?? .expense
        let frequency = RecurringFrequency(rawValue: frequencyRaw) ?? .monthly
        return RecurringRuleSnapshot(
            id: id,
            title: title,
            amount: Money(amount: amount, currency: currency),
            kind: kind,
            frequency: frequency,
            nextDueDate: nextDueDate,
            accountID: accountID,
            categoryID: categoryID,
            isActive: isActive
        )
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: RecurringRuleSnapshot) {
        title = snapshot.title
        amount = snapshot.amount.amount
        currencyCode = snapshot.amount.currency.rawValue
        kindRaw = snapshot.kind.rawValue
        frequencyRaw = snapshot.frequency.rawValue
        nextDueDate = snapshot.nextDueDate
        accountID = snapshot.accountID
        categoryID = snapshot.categoryID
        isActive = snapshot.isActive
    }
}
