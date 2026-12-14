import Testing
@testable import WalletParser

@Suite("WalletMessageParser End-to-End & Fuzz Tests")
struct WalletMessageParserTests {
    private let parser = WalletMessageParser()

    @Test("Parses bank debit SMS with high confidence")
    func bankDebitEndToEnd() {
        let input = MessageInput(
            body: "LKR 2,450.00 debited from A/C XXXX1234 at Keells Super on 14/05/2025. " +
                "Avl Bal: LKR 18,550.00. Ref: TXN88991",
            sender: "COMBANK"
        )
        let outcome = parser.parse(input)
        guard case let .transaction(tx) = outcome else {
            Issue.record("Expected transaction outcome")
            return
        }
        #expect(tx.amount.value.amount == 2450)
        #expect(tx.amount.value.currency.rawValue == "LKR")
        #expect(tx.direction == .debit)
        #expect(tx.accountLast4 == "1234")
        #expect(tx.merchant == "Keells Super")
        #expect(tx.referenceID == "TXN88991")
        #expect(tx.balance?.value.amount == 18550)
        #expect(tx.templateID == "template-a-bank-debit-credit")
        #expect(tx.confidence >= ConfidenceScorer.autoAcceptThreshold)
    }

    @Test("Rejects OTP and promo messages end-to-end")
    func rejectionsEndToEnd() {
        let otp = parser.parse(MessageInput(
            body: "Your OTP is 123456. Do not share.",
            sender: "HNB"
        ))
        #expect(otp == .rejected(.otp))

        let promo = parser.parse(MessageInput(
            body: "Exclusive 25% off offer on dining!",
            sender: "SAMPATH"
        ))
        #expect(promo == .rejected(.promo))
    }

    @Test("Fuzzes malformed and empty inputs without crashing")
    func fuzzMalformedInputs() {
        let malformed = [
            "",
            "   \n\t\u{200B}  ",
            "LKR 0.00 debited",
            "999999999999999999999999999999",
            "Random text without numbers or keywords",
            String(repeating: "A/C XXXX1234 ", count: 50)
        ]
        for body in malformed {
            _ = parser.parse(MessageInput(body: body, sender: nil))
        }
    }
}
