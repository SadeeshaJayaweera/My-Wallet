import Testing
import WalletCore

@Suite("Money Tests")
struct MoneyTests {
    @Test
    func addsAndSubtractsMatchingCurrencies() throws {
        let lhs = Money(amount: WalletDecimal(1250), currency: .lkr)
        let rhs = Money(amount: WalletDecimal(250), currency: .lkr)

        #expect(try lhs.adding(rhs) == Money(amount: WalletDecimal(1500), currency: .lkr))
        #expect(try lhs.subtracting(rhs) == Money(amount: WalletDecimal(1000), currency: .lkr))
        #expect(try lhs.isGreaterThan(rhs))
    }

    @Test
    func throwsOnCurrencyMismatch() {
        let lkr = Money(amount: WalletDecimal(100), currency: .lkr)
        let usd = Money(amount: WalletDecimal(10), currency: .usd)

        #expect(throws: MoneyError.currencyMismatch(lhs: .lkr, rhs: .usd)) {
            _ = try lkr.adding(usd)
        }
        #expect(throws: MoneyError.currencyMismatch(lhs: .lkr, rhs: .usd)) {
            _ = try lkr.subtracting(usd)
        }
    }

    @Test
    func supportsMagnitudeNegationAndRounding() {
        let raw = Money(amount: AmountDisplayFormatter.decimal("-12.345"), currency: .usd)
        #expect(raw.isNegative)
        #expect(raw.magnitude == Money(
            amount: AmountDisplayFormatter.decimal("12.345"),
            currency: .usd
        ))
        #expect(raw.negated() == Money(
            amount: AmountDisplayFormatter.decimal("12.345"),
            currency: .usd
        ))
        #expect(raw.magnitude.rounded(scale: 2) == Money(
            amount: AmountDisplayFormatter.decimal("12.34"),
            currency: .usd
        ))
    }
}
