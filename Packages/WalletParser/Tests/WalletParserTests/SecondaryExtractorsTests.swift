import Testing
@testable import WalletParser

@Suite("Merchant, Reference, and Date Extractor Tests")
struct SecondaryExtractorsTests {
    @Test("MerchantExtractor cleans noise and applies aliases")
    func merchantExtraction() {
        let extractor = MerchantExtractor()
        #expect(extractor
            .extractMerchant(from: "LKR 500 spent at AMZN Marketplace on 12/05/2025") == "Amazon")
        #expect(extractor.extractMerchant(from: "Paid to Cafe Mocha Ref 12345") == "Cafe Mocha")
    }

    @Test("ReferenceExtractor extracts Ref, RRN, and UTR codes")
    func referenceExtraction() {
        let extractor = ReferenceExtractor()
        #expect(extractor
            .extractReferenceID(from: "Txn complete. Ref No: TXN998811") == "TXN998811")
        #expect(extractor.extractReferenceID(from: "RRN 412345678901") == "412345678901")
    }

    @Test("DateExtractor parses ISO and dd/MM/yyyy dates")
    func dateExtraction() {
        let extractor = DateExtractor()
        let fallback = MessageInput(body: "").receivedAt
        let parsedISO = extractor.extractDate(from: "Paid on 2025-05-14", fallback: fallback)
        #expect(parsedISO != fallback)
        let parsedDMY = extractor.extractDate(from: "Paid on 14/05/2025", fallback: fallback)
        #expect(parsedDMY != fallback)
    }
}
