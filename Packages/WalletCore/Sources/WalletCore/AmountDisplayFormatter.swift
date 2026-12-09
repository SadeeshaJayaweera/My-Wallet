import Foundation

/// Pure-Swift alias for `Foundation.Decimal` used across monetary APIs.
public typealias WalletDecimal = Decimal

/// Semantic transaction flow used to determine amount sign, color, and speech.
public enum AmountKind: String, CaseIterable, Sendable {
    /// Positive inflow such as salary, refund, or deposit.
    case income
    /// Negative outflow such as purchase, bill, or withdrawal.
    case expense
    /// Account-to-account transfer without net-worth change.
    case transfer
    /// Unsigned balance or budget total.
    case neutral
}

/// Pure-Swift formatter producing visual currency strings and VoiceOver speech
/// backed strictly by `Decimal` values.
public struct AmountDisplayFormatter: Sendable {
    private let localeIdentifier: String

    /// Creates a formatter using the specified locale identifier for separators.
    public init(localeIdentifier: String = "en_US") {
        self.localeIdentifier = localeIdentifier
    }

    /// Parses a decimal string safely, returning `.zero` when invalid.
    public static func decimal(_ string: String) -> Decimal {
        Decimal(string: string) ?? .zero
    }

    /// Formats a `Decimal` amount with explicit sign and currency prefix.
    public func formattedText(
        amount: Decimal,
        currencyCode: String,
        kind: AmountKind,
        showDecimals: Bool = true
    ) -> String {
        let magnitude = absoluteValue(of: amount)
        let numberText = formatNumber(
            magnitude,
            minDecimals: showDecimals ? 2 : 0,
            maxDecimals: showDecimals ? 2 : 0
        )
        let prefix = signPrefix(for: kind, amount: amount)
        return "\(prefix)\(currencyCode.uppercased()) \(numberText)"
    }

    /// Builds a natural VoiceOver description such as `"spent 1,250 rupees"`.
    public func accessibilityLabel(
        amount: Decimal,
        currencyCode: String,
        kind: AmountKind
    ) -> String {
        let magnitude = absoluteValue(of: amount)
        let hasFraction = hasNonZeroFraction(magnitude)
        let numberText = formatNumber(
            magnitude,
            minDecimals: hasFraction ? 2 : 0,
            maxDecimals: 2
        )
        let unit = spokenCurrencyUnit(for: currencyCode, isSingular: magnitude == 1)
        let verb = spokenVerb(for: kind)

        if verb.isEmpty {
            return "\(numberText) \(unit)"
        }
        return "\(verb) \(numberText) \(unit)"
    }

    private func absoluteValue(of value: Decimal) -> Decimal {
        value < 0 ? -value : value
    }

    private func hasNonZeroFraction(_ value: Decimal) -> Bool {
        var input = value
        var rounded = Decimal()
        NSDecimalRound(&rounded, &input, 0, .down)
        return input != rounded
    }

    private func signPrefix(for kind: AmountKind, amount: Decimal) -> String {
        if amount == 0 {
            return ""
        }
        switch kind {
        case .income:
            return "+"
        case .expense:
            return "-"
        case .transfer, .neutral:
            return ""
        }
    }

    private func spokenVerb(for kind: AmountKind) -> String {
        switch kind {
        case .income:
            "received"
        case .expense:
            "spent"
        case .transfer:
            "transferred"
        case .neutral:
            ""
        }
    }

    private func spokenCurrencyUnit(for code: String, isSingular: Bool) -> String {
        switch code.uppercased() {
        case "LKR", "INR", "PKR", "NPR":
            isSingular ? "rupee" : "rupees"
        case "USD", "AUD", "CAD", "SGD":
            isSingular ? "dollar" : "dollars"
        case "EUR":
            isSingular ? "euro" : "euros"
        case "GBP":
            isSingular ? "pound" : "pounds"
        default:
            code.uppercased()
        }
    }

    private func formatNumber(
        _ value: Decimal,
        minDecimals: Int,
        maxDecimals: Int
    ) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: localeIdentifier)
        formatter.usesGroupingSeparator = true
        formatter.minimumFractionDigits = minDecimals
        formatter.maximumFractionDigits = maxDecimals
        formatter.roundingMode = .halfEven
        return formatter.string(from: value as NSDecimalNumber) ?? "\(value)"
    }
}
