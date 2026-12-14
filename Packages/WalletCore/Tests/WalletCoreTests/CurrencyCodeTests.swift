import Testing
import WalletCore

@Suite("CurrencyCode Tests")
struct CurrencyCodeTests {
    @Test
    func normalizesCaseAndWhitespace() throws {
        let code = try CurrencyCode("  lkr ")
        #expect(code == .lkr)
        #expect(code.rawValue == "LKR")
    }

    @Test
    func rejectsInvalidLengthAndDigits() {
        #expect(throws: CurrencyCodeError.invalidCode("US")) {
            _ = try CurrencyCode("US")
        }
        #expect(throws: CurrencyCodeError.invalidCode("US1")) {
            _ = try CurrencyCode("US1")
        }
        #expect(throws: CurrencyCodeError.invalidCode("")) {
            _ = try CurrencyCode("")
        }
    }
}
