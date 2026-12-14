import Testing
@testable import WalletParser

@Suite("MessageClassifier Tests")
struct MessageClassifierTests {
    private let classifier = MessageClassifier()

    @Test("Rejects OTP, failed, promo, and info messages")
    func rejectsNonTransactions() {
        #expect(classifier
            .classify(lowercasedBody: "your otp is 482910. do not share.") == .rejected(.otp))
        #expect(classifier
            .classify(lowercasedBody: "txn of lkr 500 declined due to insufficient funds") ==
            .rejected(.failed))
        #expect(classifier
            .classify(lowercasedBody: "get 20% off with our exclusive card offer!") ==
            .rejected(.promo))
        #expect(classifier
            .classify(lowercasedBody: "your e-statement is ready for viewing") == .rejected(.info))
    }

    @Test("Allows legitimate debit and credit transactions")
    func allowsTransactions() {
        #expect(classifier
            .classify(lowercasedBody: "lkr 1,250.00 debited from acct xx1234 at cafe") ==
            .transactionCandidate)
        #expect(classifier
            .classify(lowercasedBody: "lkr 50,000.00 credited to acct xx1234") ==
            .transactionCandidate)
    }
}
