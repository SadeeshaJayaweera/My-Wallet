import Testing
import WalletCore

@Suite("AmountDisplayFormatter Tests")
struct AmountDisplayFormatterTests {
    private let formatter = AmountDisplayFormatter()

    @Test
    func formatsExpenseWithMinusAndSpokenRupees() {
        let amount = WalletDecimal(1250)
        let visual = formatter.formattedText(
            amount: amount,
            currencyCode: "LKR",
            kind: .expense
        )
        let speech = formatter.accessibilityLabel(
            amount: amount,
            currencyCode: "LKR",
            kind: .expense
        )

        #expect(visual == "-LKR 1,250.00")
        #expect(speech == "spent 1,250 rupees")
    }

    @Test
    func formatsIncomeAndTransferWithExpectedPrefixes() {
        #expect(
            formatter.formattedText(amount: WalletDecimal(5000), currencyCode: "lkr", kind: .income)
                == "+LKR 5,000.00"
        )
        #expect(
            formatter.accessibilityLabel(
                amount: WalletDecimal(5000),
                currencyCode: "LKR",
                kind: .income
            ) == "received 5,000 rupees"
        )
        #expect(
            formatter.formattedText(
                amount: WalletDecimal(250),
                currencyCode: "USD",
                kind: .transfer
            ) == "USD 250.00"
        )
        #expect(
            formatter.accessibilityLabel(
                amount: WalletDecimal(250),
                currencyCode: "USD",
                kind: .transfer
            ) == "transferred 250 dollars"
        )
    }

    @Test
    func handlesFractionsSingularUnitsAndZero() {
        let fractional = AmountDisplayFormatter.decimal("1250.50")
        #expect(
            formatter.accessibilityLabel(amount: fractional, currencyCode: "EUR", kind: .neutral)
                == "1,250.50 euros"
        )
        #expect(
            formatter.accessibilityLabel(
                amount: WalletDecimal(1),
                currencyCode: "USD",
                kind: .expense
            ) == "spent 1 dollar"
        )
        #expect(
            formatter.formattedText(amount: .zero, currencyCode: "LKR", kind: .expense)
                == "LKR 0.00"
        )
    }
}
