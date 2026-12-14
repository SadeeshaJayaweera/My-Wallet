import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for a savings goal.
@Model
public final class GoalModel {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var targetAmount: Decimal
    public var savedAmount: Decimal
    public var currencyCode: String
    public var targetDate: Date?
    public var iconName: String
    public var colorToken: String

    /// Creates a SwiftData goal model.
    public init(
        id: UUID = UUID(),
        name: String,
        targetAmount: Decimal,
        savedAmount: Decimal = 0,
        currencyCode: String,
        targetDate: Date? = nil,
        iconName: String = "target",
        colorToken: String = "accent"
    ) {
        self.id = id
        self.name = name
        self.targetAmount = targetAmount
        self.savedAmount = savedAmount
        self.currencyCode = currencyCode
        self.targetDate = targetDate
        self.iconName = iconName
        self.colorToken = colorToken
    }

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> GoalSnapshot {
        let currency = (try? CurrencyCode(currencyCode)) ?? .lkr
        return GoalSnapshot(
            id: id,
            name: name,
            targetAmount: Money(amount: targetAmount, currency: currency),
            savedAmount: Money(amount: savedAmount, currency: currency),
            targetDate: targetDate,
            iconName: iconName,
            colorToken: colorToken
        )
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: GoalSnapshot) {
        name = snapshot.name
        targetAmount = snapshot.targetAmount.amount
        savedAmount = snapshot.savedAmount.amount
        currencyCode = snapshot.targetAmount.currency.rawValue
        targetDate = snapshot.targetDate
        iconName = snapshot.iconName
        colorToken = snapshot.colorToken
    }
}
