import Testing
@testable import WalletParser

@Suite("Direction, AccountHint, and Balance Extractor Tests")
struct CoreExtractorsTests {
    @Test("DirectionDetector identifies debit, credit, and unknown")
    func directionDetection() {
        let detector = DirectionDetector()
        #expect(detector.detect(lowercasedBody: "lkr 500 spent at cafe") == .debit)
        #expect(detector.detect(lowercasedBody: "lkr 1000 credited to acct") == .credit)
        #expect(detector.detect(lowercasedBody: "lkr 500 refund processed") == .credit)
        #expect(detector.detect(lowercasedBody: "lkr 500 notification") == .unknown)
    }

    @Test("AccountHintExtractor extracts only last 4 digits")
    func accountHint() {
        let extractor = AccountHintExtractor()
        #expect(extractor.extractLast4(from: "debited from Acct XXXX1234") == "1234")
        #expect(extractor.extractLast4(from: "Card ending 9876") == "9876")
        #expect(extractor.extractLast4(from: "no account here") == nil)
    }

    @Test("BalanceExtractor extracts available balance")
    func balanceExtraction() {
        let extractor = BalanceExtractor()
        let balance = extractor.extractBalance(from: "LKR 500 spent. Avl Bal: LKR 12,500.00")
        #expect(balance?.value.amount == 12500)
        #expect(balance?.value.currency.rawValue == "LKR")
    }
}
