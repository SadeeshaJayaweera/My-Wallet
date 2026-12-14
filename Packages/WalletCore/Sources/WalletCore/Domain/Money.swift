import Foundation

/// Errors thrown when combining `Money` values with mismatched currencies.
public enum MoneyError: Error, Equatable, LocalizedError, Sendable {
    /// Attempted arithmetic or comparison between two distinct currencies.
    case currencyMismatch(lhs: CurrencyCode, rhs: CurrencyCode)

    public var errorDescription: String? {
        switch self {
        case let .currencyMismatch(lhs, rhs):
            "Cannot combine \(lhs.rawValue) with \(rhs.rawValue)."
        }
    }
}

/// Immutable monetary value pairing a `Decimal` amount with an ISO 4217
/// `CurrencyCode`. Never uses floating-point `Double`.
public struct Money: Hashable, Codable, Sendable {
    /// Exact decimal amount.
    public let amount: Decimal

    /// Validated ISO 4217 currency code.
    public let currency: CurrencyCode

    /// Creates a `Money` value from an exact `Decimal` and `CurrencyCode`.
    public init(amount: Decimal, currency: CurrencyCode) {
        self.amount = amount
        self.currency = currency
    }

    /// Creates a zero-valued `Money` instance for the given currency.
    public static func zero(currency: CurrencyCode) -> Money {
        Money(amount: .zero, currency: currency)
    }

    /// Returns `true` when the decimal amount equals zero.
    public var isZero: Bool {
        amount == .zero
    }

    /// Returns `true` when the decimal amount is strictly less than zero.
    public var isNegative: Bool {
        amount < .zero
    }

    /// Returns a new `Money` value with a non-negative amount.
    public var magnitude: Money {
        Money(amount: amount < .zero ? -amount : amount, currency: currency)
    }

    /// Returns a new `Money` value with the opposite sign.
    public func negated() -> Money {
        Money(amount: -amount, currency: currency)
    }

    /// Adds another `Money` value after verifying matching currencies.
    public func adding(_ other: Money) throws -> Money {
        try assertSameCurrency(other)
        return Money(amount: amount + other.amount, currency: currency)
    }

    /// Subtracts another `Money` value after verifying matching currencies.
    public func subtracting(_ other: Money) throws -> Money {
        try assertSameCurrency(other)
        return Money(amount: amount - other.amount, currency: currency)
    }

    /// Compares two `Money` values with matching currencies.
    public func isGreaterThan(_ other: Money) throws -> Bool {
        try assertSameCurrency(other)
        return amount > other.amount
    }

    /// Rounds the decimal amount using banker's rounding by default.
    public func rounded(
        scale: Int = 2,
        mode: NSDecimalNumber.RoundingMode = .bankers
    ) -> Money {
        var input = amount
        var result = Decimal()
        NSDecimalRound(&result, &input, scale, mode)
        return Money(amount: result, currency: currency)
    }

    private func assertSameCurrency(_ other: Money) throws {
        guard currency == other.currency else {
            throw MoneyError.currencyMismatch(lhs: currency, rhs: other.currency)
        }
    }
}
