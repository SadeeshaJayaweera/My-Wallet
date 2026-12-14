import Foundation

/// Converts `Money` between currencies using exact `Decimal` exchange rates.
public struct CurrencyConverter: Sendable {
    private let ratesFromUSD: [String: Decimal]

    /// Creates a converter with exchange rates relative to USD (e.g. `["LKR": 300, "EUR": 0.92]`).
    public init(ratesFromUSD: [String: Decimal] = [
        "USD": 1,
        "LKR": 300,
        "INR": 84,
        "EUR": 0.92,
        "GBP": 0.79
    ]) {
        self.ratesFromUSD = ratesFromUSD
    }

    /// Converts `money` into `targetCurrency`, returning `nil` if a rate is missing.
    public func convert(_ money: Money, to targetCurrency: CurrencyCode) -> Money? {
        if money.currency == targetCurrency {
            return money
        }
        guard let fromRate = ratesFromUSD[money.currency.rawValue],
              let toRate = ratesFromUSD[targetCurrency.rawValue],
              fromRate > 0
        else {
            return nil
        }
        let inUSD = money.amount / fromRate
        return Money(amount: inUSD * toRate, currency: targetCurrency)
    }
}
