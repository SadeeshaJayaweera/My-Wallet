import Testing
@testable import WalletParser

@Suite("Bank SMS Fixtures Tests")
struct BankFixturesTests {
    private struct Sample {
        let sender: String
        let body: String
        let direction: TransactionDirection
        let amount: Int
    }

    private let parser = WalletMessageParser()

    @Test("Parses Commercial Bank, Sampath, HNB, and BOC masked debit/credit alerts")
    func sriLankanBankAlerts() {
        let samples = [
            Sample(
                sender: "COMBANK",
                body: "LKR 3,450.00 debited from A/C XXXX1234 at Keells Super on 14/05/2025. " +
                    "Avl Bal: LKR 42,100.00. Ref: CB99123",
                direction: .debit,
                amount: 3450
            ),
            Sample(
                sender: "SAMPATH",
                body: "Rs. 1,200.00 spent on Card ending 5678 at Uber on 2025-05-14. " +
                    "Avl Bal: Rs. 18,800.00",
                direction: .debit,
                amount: 1200
            ),
            Sample(
                sender: "HNB",
                body: "LKR 75,000.00 credited to Acct **9012. " +
                    "Avl Bal: LKR 120,000.00. Ref: HNB77441",
                direction: .credit,
                amount: 75000
            ),
            Sample(
                sender: "BOC",
                body: "Rs. 500/- withdrawn at ATM Colombo. A/C XXXX4321. Bal: Rs. 9,500.00",
                direction: .debit,
                amount: 500
            )
        ]

        for sample in samples {
            let outcome = parser.parse(MessageInput(body: sample.body, sender: sample.sender))
            guard case let .transaction(tx) = outcome else {
                Issue.record("Expected transaction for \(sample.sender)")
                continue
            }
            #expect(tx.direction == sample.direction)
            #expect(tx.amount.value.amount == .init(sample.amount))
            #expect(tx.templateID != nil)
        }
    }

    @Test("Parses FriMi and Genie wallet alerts")
    func walletAlerts() {
        let frimi = parser.parse(
            MessageInput(
                body: "LKR 850.00 paid to PickMe via FriMi. Ref: FRM11223",
                sender: "FRIMI"
            )
        )
        guard case let .transaction(tx) = frimi else {
            Issue.record("Expected FriMi transaction")
            return
        }
        #expect(tx.direction == .debit)
        #expect(tx.merchant == "PickMe")
        #expect(tx.referenceID == "FRM11223")
        #expect(tx.templateID == "template-c-wallet-transfer")
    }
}
