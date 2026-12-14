import Testing
@testable import WalletParser

@Suite("ParserDomainModels Tests")
struct ParserDomainModelsTests {
    @Test("ParserCurrencyCode validates 3-letter ASCII codes")
    func currencyValidation() throws {
        let lkr = try ParserCurrencyCode("lkr")
        #expect(lkr.rawValue == "LKR")

        #expect(throws: ParserError.self) {
            _ = try ParserCurrencyCode("12")
        }
        #expect(throws: ParserError.self) {
            _ = try ParserCurrencyCode("USDD")
        }
    }

    @Test("ParsedTransaction and ParseOutcome support Equatable")
    func outcomeEquatable() throws {
        let lkr = try ParserCurrencyCode("LKR")
        let money = ParserMoney(amount: 1250, currency: lkr)
        let tx = ParsedTransaction(
            amount: ParsedField(value: money, location: 0, length: 12),
            direction: .debit,
            accountLast4: "1234",
            merchant: "Cafe",
            referenceID: "REF99",
            confidence: 0.92
        )
        let outcome = ParseOutcome.transaction(tx)
        if case let .transaction(decoded) = outcome {
            #expect(decoded.amount.value.amount == 1250)
            #expect(decoded.direction == .debit)
            #expect(decoded.accountLast4 == "1234")
        } else {
            Issue.record("Expected transaction outcome")
        }
    }
}
