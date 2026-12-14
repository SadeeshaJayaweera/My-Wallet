import Testing
@testable import WalletCore

@Suite("TransactionUndoBuffer Tests")
struct TransactionUndoBufferTests {
    @Test
    func recordsAndPopsLastDeletedTransaction() {
        let account = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        let tx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 350, currency: .lkr),
            accountID: account.id
        )

        var buffer = TransactionUndoBuffer()
        #expect(buffer.lastDeleted == nil)

        buffer.recordDeletion(tx)
        #expect(buffer.lastDeleted?.id == tx.id)

        let popped = buffer.popUndo()
        #expect(popped?.id == tx.id)
        #expect(buffer.lastDeleted == nil)
    }
}
