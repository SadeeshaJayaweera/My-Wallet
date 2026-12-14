import Testing
@testable import WalletCore

@Suite("AmountKeypadState Tests")
struct AmountKeypadStateTests {
    @Test
    func handlesDigitsDecimalSeparatorAndBackspace() {
        var keypad = AmountKeypadState()
        #expect(keypad.decimalValue == 0)

        keypad.appendDigit("1")
        keypad.appendDigit("2")
        keypad.appendDecimalSeparator()
        keypad.appendDigit("5")
        keypad.appendDigit("0")
        keypad.appendDigit("9")
        #expect(keypad.rawInput == "12.50")

        keypad.backspace()
        #expect(keypad.rawInput == "12.5")

        keypad.clear()
        #expect(keypad.rawInput == "0")
        #expect(keypad.decimalValue == 0)
    }

    @Test
    func ignoresDuplicateDecimalSeparatorsAndNonDigits() {
        var keypad = AmountKeypadState(initialAmount: 45)
        keypad.appendDecimalSeparator()
        keypad.appendDecimalSeparator()
        keypad.appendDigit("a")
        keypad.appendDigit("5")
        #expect(keypad.rawInput == "45.5")
    }
}
