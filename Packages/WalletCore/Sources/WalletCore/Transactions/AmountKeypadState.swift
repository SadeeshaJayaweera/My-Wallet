import Foundation

/// Pure-Swift state machine for entering monetary amounts via a numeric keypad.
public struct AmountKeypadState: Equatable, Sendable {
    public private(set) var rawInput: String
    public let maxIntegerDigits: Int
    public let maxFractionDigits: Int

    /// Creates an amount keypad state, optionally seeded with an initial decimal.
    public init(
        initialAmount: Decimal? = nil,
        maxIntegerDigits: Int = 10,
        maxFractionDigits: Int = 2
    ) {
        self.maxIntegerDigits = max(1, maxIntegerDigits)
        self.maxFractionDigits = max(0, maxFractionDigits)
        if let initialAmount, initialAmount > 0 {
            rawInput = NSDecimalNumber(decimal: initialAmount).stringValue
        } else {
            rawInput = "0"
        }
    }

    /// Current parsed decimal value, or `0` if empty.
    public var decimalValue: Decimal {
        Decimal(string: rawInput) ?? 0
    }

    /// Appends a single digit (`"0"`–`"9"`).
    public mutating func appendDigit(_ digit: Character) {
        guard digit.isASCII, digit.isNumber else { return }
        if rawInput == "0" {
            rawInput = String(digit)
            return
        }
        let parts = rawInput.split(separator: ".", omittingEmptySubsequences: false)
        if parts.count == 2 {
            if parts[1].count < maxFractionDigits {
                rawInput.append(digit)
            }
        } else if rawInput.count < maxIntegerDigits {
            rawInput.append(digit)
        }
    }

    /// Appends a decimal separator if one is not already present.
    public mutating func appendDecimalSeparator() {
        guard maxFractionDigits > 0, !rawInput.contains(".") else { return }
        rawInput.append(".")
    }

    /// Removes the last character, resetting to `"0"` when empty.
    public mutating func backspace() {
        guard rawInput.count > 1 else {
            rawInput = "0"
            return
        }
        rawInput.removeLast()
    }

    /// Resets the input back to `"0"`.
    public mutating func clear() {
        rawInput = "0"
    }
}
