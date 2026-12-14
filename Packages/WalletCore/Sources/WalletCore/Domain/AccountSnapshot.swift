import Foundation

/// Supported wallet and financial account categories.
public enum AccountType: String, CaseIterable, Codable, Sendable {
    /// Physical cash wallet.
    case cash
    /// Bank checking or savings account.
    case bank
    /// Credit or debit card.
    case card
    /// Mobile or digital e-wallet.
    case eWallet
}

/// Pure-Swift value snapshot of a wallet/account record.
public struct AccountSnapshot: Identifiable, Hashable, Codable, Sendable {
    /// Stable unique identifier.
    public let id: UUID
    /// User-facing account name.
    public var name: String
    /// Account category.
    public var type: AccountType
    /// Account currency.
    public var currency: CurrencyCode
    /// Initial balance when the account was opened.
    public var openingBalance: Decimal
    /// Optional last 4 digits of the account or card.
    public var lastFourDigits: String?
    /// SF Symbol name for display.
    public var iconName: String
    /// Semantic color token for display.
    public var colorToken: String
    /// Display order index.
    public var sortOrder: Int
    /// Whether the account is archived from active selection.
    public var isArchived: Bool
    /// Creation timestamp.
    public var createdAt: Date

    /// Creates an account snapshot.
    public init(
        id: UUID = UUID(),
        name: String,
        type: AccountType,
        currency: CurrencyCode = .lkr,
        openingBalance: Decimal = .zero,
        lastFourDigits: String? = nil,
        iconName: String = "wallet.pass.fill",
        colorToken: String = "accent",
        sortOrder: Int = 0,
        isArchived: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.currency = currency
        self.openingBalance = openingBalance
        self.lastFourDigits = lastFourDigits
        self.iconName = iconName
        self.colorToken = colorToken
        self.sortOrder = sortOrder
        self.isArchived = isArchived
        self.createdAt = createdAt
    }
}
