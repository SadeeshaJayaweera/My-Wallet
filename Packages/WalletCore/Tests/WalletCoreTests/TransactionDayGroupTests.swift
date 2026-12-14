import Testing
@testable import WalletCore

@Suite("TransactionDayGroup Tests")
struct TransactionDayGroupTests {
    @Test
    func groupsAndSortsTransactionsByDay() {
        let account = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        let today = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 100, currency: .lkr),
            accountID: account.id,
            occurredAt: .now
        )
        let yesterday = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 200, currency: .lkr),
            accountID: account.id,
            occurredAt: .now.addingTimeInterval(-86400)
        )

        let groups = TransactionDayGroup.group([yesterday, today])
        #expect(groups.count == 2)
        #expect(groups.first?.transactions.first?.id == today.id)
        #expect(groups.last?.transactions.first?.id == yesterday.id)
    }
}
