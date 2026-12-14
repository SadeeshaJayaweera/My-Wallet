import Foundation
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("Transactions ViewModels Tests")
struct TransactionsViewModelsTests {
    @Test
    @MainActor
    func listViewModelLoadsFiltersPaginatesAndUndoesDelete() async {
        let account = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        let tx1 = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 500, currency: .lkr),
            accountID: account.id,
            merchant: "Coffee"
        )
        let tx2 = TransactionSnapshot(
            kind: .income,
            money: Money(amount: 10000, currency: .lkr),
            accountID: account.id,
            merchant: "Bonus"
        )

        let repo = InMemoryTransactionRepository(initialTransactions: [tx1, tx2])
        let vm = TransactionsListViewModel(repository: repo, pageSize: 1)

        await vm.loadInitial()
        #expect(vm.transactions.count == 1)
        #expect(vm.hasMore)

        await vm.loadMore()
        #expect(vm.transactions.count == 2)
        #expect(!vm.hasMore)

        await vm.delete(tx1)
        #expect(vm.transactions.count == 1)
        #expect(vm.undoCandidate?.id == tx1.id)

        await vm.undoDelete()
        #expect(vm.transactions.count == 2)
        #expect(vm.undoCandidate == nil)
    }

    @Test
    @MainActor
    func editorViewModelValidatesAndSavesTransaction() async throws {
        let account = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        let repo = InMemoryTransactionRepository()
        let vm = TransactionEditorViewModel(
            defaultAccountID: account.id,
            transactionRepository: repo
        )

        let invalidSave = await vm.save()
        #expect(!invalidSave)
        #expect(vm.validationError != nil)

        vm.keypad.appendDigit("2")
        vm.keypad.appendDigit("5")
        vm.keypad.appendDigit("0")
        vm.merchant = "Bakery"

        let validSave = await vm.save()
        #expect(validSave)
        #expect(vm.validationError == nil)

        let count = try await repo.count(query: TransactionQuery())
        #expect(count == 1)
    }
}
