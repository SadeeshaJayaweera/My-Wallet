import Foundation

/// User preferences controlling default currency, locale formatting, and
/// decimal display across WalletTrack.
public struct CurrencySettings: Equatable, Codable, Sendable {
    /// Primary currency code used for new accounts and summary totals.
    public var defaultCurrency: CurrencyCode

    /// Locale identifier used for grouping and decimal separators.
    public var localeIdentifier: String

    /// Whether fractional minor units are displayed by default.
    public var showDecimals: Bool

    /// First day of the budget month (1...28).
    public var firstDayOfMonth: Int

    /// Default settings tailored for Sri Lankan Rupee (`LKR`).
    public static let `default` = CurrencySettings(
        defaultCurrency: .lkr,
        localeIdentifier: "en_LK",
        showDecimals: true,
        firstDayOfMonth: 1
    )

    /// Creates currency settings, clamping `firstDayOfMonth` to `1...28`.
    public init(
        defaultCurrency: CurrencyCode = .lkr,
        localeIdentifier: String = "en_LK",
        showDecimals: Bool = true,
        firstDayOfMonth: Int = 1
    ) {
        self.defaultCurrency = defaultCurrency
        self.localeIdentifier = localeIdentifier
        self.showDecimals = showDecimals
        self.firstDayOfMonth = min(max(firstDayOfMonth, 1), 28)
    }
}
