import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for a user's wallet or bank account.
@Model
public final class AccountModel {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var typeRaw: String
    public var currencyCode: String
    public var openingBalance: Decimal
    public var iconName: String
    public var colorToken: String
    public var sortOrder: Int
    public var isArchived: Bool
    public var createdAt: Date

    /// Creates a SwiftData account model.
    public init(
        id: UUID = UUID(),
        name: String,
        typeRaw: String,
        currencyCode: String,
        openingBalance: Decimal = 0,
        iconName: String = "wallet.pass",
        colorToken: String = "accent",
        sortOrder: Int = 0,
        isArchived: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.typeRaw = typeRaw
        self.currencyCode = currencyCode
        self.openingBalance = openingBalance
        self.iconName = iconName
        self.colorToken = colorToken
        self.sortOrder = sortOrder
        self.isArchived = isArchived
        self.createdAt = createdAt
    }

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> AccountSnapshot {
        let type = AccountType(rawValue: typeRaw) ?? .cash
        let currency = (try? CurrencyCode(currencyCode)) ?? .lkr
        return AccountSnapshot(
            id: id,
            name: name,
            type: type,
            currency: currency,
            openingBalance: openingBalance,
            iconName: iconName,
            colorToken: colorToken,
            sortOrder: sortOrder,
            isArchived: isArchived,
            createdAt: createdAt
        )
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: AccountSnapshot) {
        name = snapshot.name
        typeRaw = snapshot.type.rawValue
        currencyCode = snapshot.currency.rawValue
        openingBalance = snapshot.openingBalance
        iconName = snapshot.iconName
        colorToken = snapshot.colorToken
        sortOrder = snapshot.sortOrder
        isArchived = snapshot.isArchived
        createdAt = snapshot.createdAt
    }
}
