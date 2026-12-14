import Testing
@testable import WalletParser

@Suite("AmountExtractor Tests")
struct AmountExtractorTests {
    private let extractor = AmountExtractor()

    @Test("Extracts standard, lakh, and European formatted amounts")
    func formats() {
        let standard = extractor.extractPrimaryAmount(from: "LKR 1,250.00 debited")
        #expect(standard?.value.amount == extractor.parseDecimal("1250.00"))
        #expect(standard?.value.currency.rawValue == "LKR")

        let lakh = extractor.extractPrimaryAmount(from: "INR 1,25,000.50 credited")
        #expect(lakh?.value.amount == extractor.parseDecimal("125000.50"))
        #expect(lakh?.value.currency.rawValue == "INR")

        let euro = extractor.extractPrimaryAmount(from: "EUR 1.250,75 spent")
        #expect(euro?.value.amount == extractor.parseDecimal("1250.75"))
        #expect(euro?.value.currency.rawValue == "EUR")
    }

    @Test("Resolves Rs variants, symbols, and currency suffixes")
    func symbolsAndSuffixes() {
        let rs = extractor.extractPrimaryAmount(from: "Rs. 500/- paid at Cafe")
        #expect(rs?.value.amount == 500)
        #expect(rs?.value.currency.rawValue == "LKR")

        let usd = extractor.extractPrimaryAmount(from: "49.99 USD charged")
        #expect(usd?.value.amount == extractor.parseDecimal("49.99"))
        #expect(usd?.value.currency.rawValue == "USD")

        let symbol = extractor.extractPrimaryAmount(from: "Paid ₹250.00 to Store")
        #expect(symbol?.value.amount == 250)
        #expect(symbol?.value.currency.rawValue == "INR")
    }
}
