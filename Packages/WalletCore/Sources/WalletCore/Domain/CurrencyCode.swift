import Foundation

/// Errors thrown when constructing an invalid ISO 4217 currency code.
public enum CurrencyCodeError: Error, Equatable, LocalizedError, Sendable {
    /// The provided string is not a 3-letter ASCII alphabetic code.
    case invalidCode(String)

    public var errorDescription: String? {
        switch self {
        case let .invalidCode(value):
            "Invalid ISO 4217 currency code: '\(value)'."
        }
    }
}

/// Validated three-letter uppercase ISO 4217 currency identifier.
public struct CurrencyCode: Hashable, Codable, Sendable {
    /// Uppercase 3-letter ISO 4217 code (for example `"LKR"` or `"USD"`).
    public let rawValue: String

    /// Sri Lankan Rupee (`LKR`).
    public static let lkr = CurrencyCode(unchecked: "LKR")

    /// United States Dollar (`USD`).
    public static let usd = CurrencyCode(unchecked: "USD")

    /// Euro (`EUR`).
    public static let eur = CurrencyCode(unchecked: "EUR")

    /// British Pound Sterling (`GBP`).
    public static let gbp = CurrencyCode(unchecked: "GBP")

    /// Indian Rupee (`INR`).
    public static let inr = CurrencyCode(unchecked: "INR")

    /// Creates a validated currency code, normalizing whitespace and case.
    public init(_ rawValue: String) throws {
        let normalized = rawValue.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard Self.isValidISO4217Shape(normalized) else {
            throw CurrencyCodeError.invalidCode(rawValue)
        }
        self.rawValue = normalized
    }

    private init(unchecked: String) {
        rawValue = unchecked
    }

    private static func isValidISO4217Shape(_ code: String) -> Bool {
        guard code.count == 3 else { return false }
        return code.unicodeScalars.allSatisfy { scalar in
            scalar.value >= 65 && scalar.value <= 90
        }
    }
}
