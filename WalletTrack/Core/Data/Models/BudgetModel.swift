import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for a category spending budget.
@Model
public final class BudgetModel {
    @Attribute(.unique) public var id: UUID
    public var categoryID: UUID
    public var limitAmount: Decimal
    public var currencyCode: String
    public var periodRaw: String
    public var rolloverEnabled: Bool
    public var startDate: Date

    /// Creates a SwiftData budget model.
    public init(
        id: UUID = UUID(),
        categoryID: UUID,
        limitAmount: Decimal,
        currencyCode: String,
        periodRaw: String = BudgetPeriod.monthly.rawValue,
        rolloverEnabled: Bool = false,
        startDate: Date = Date()
    ) {
        self.id = id
        self.categoryID = categoryID
        self.limitAmount = limitAmount
        self.currencyCode = currencyCode
        self.periodRaw = periodRaw
        self.rolloverEnabled = rolloverEnabled
        self.startDate = startDate
    }

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> BudgetSnapshot {
        let currency = (try? CurrencyCode(currencyCode)) ?? .lkr
        let period = BudgetPeriod(rawValue: periodRaw) ?? .monthly
        return BudgetSnapshot(
            id: id,
            categoryID: categoryID,
            limit: Money(amount: limitAmount, currency: currency),
            period: period,
            rolloverEnabled: rolloverEnabled,
            startDate: startDate
        )
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: BudgetSnapshot) {
        categoryID = snapshot.categoryID
        limitAmount = snapshot.limit.amount
        currencyCode = snapshot.limit.currency.rawValue
        periodRaw = snapshot.period.rawValue
        rolloverEnabled = snapshot.rolloverEnabled
        startDate = snapshot.startDate
    }
}
