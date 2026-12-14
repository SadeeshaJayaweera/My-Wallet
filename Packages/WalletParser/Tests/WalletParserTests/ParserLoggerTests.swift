import Testing
@testable import WalletParser

@Suite("ParserLogger Tests")
struct ParserLoggerTests {
    @Test("Redacts raw message body to character count placeholder")
    func redactStripsBody() {
        let raw = "LKR 1,250.00 debited from A/C XX1234 at Cafe"
        let redacted = ParserLogger.redact(raw)
        #expect(!redacted.contains("1,250.00"))
        #expect(!redacted.contains("Cafe"))
        #expect(redacted == "<redacted:\(raw.count) chars>")
    }
}
