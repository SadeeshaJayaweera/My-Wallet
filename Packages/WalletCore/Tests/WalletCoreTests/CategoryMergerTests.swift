import Testing
@testable import WalletCore

@Suite("CategoryMerger Tests")
struct CategoryMergerTests {
    @Test
    func reassignsTransactionsAndDeletesSourceCategory() async throws {
        let oldCat = CategorySnapshot(
            name: "Fast Food",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense
        )
        let newCat = CategorySnapshot(
            name: "Dining",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense
        )
        let account = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        let tx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 500, currency: .lkr),
            accountID: account.id,
            categoryID: oldCat.id
        )

        let catRepo = InMemoryCategoryRepository(initialCategories: [oldCat, newCat])
        let txRepo = InMemoryTransactionRepository(initialTransactions: [tx])
        let merger = CategoryMerger(
            categoryRepository: catRepo,
            transactionRepository: txRepo
        )

        try await merger.deleteCategory(id: oldCat.id, reassignTo: newCat.id)

        let remainingCats = try await catRepo.fetchAll(kind: nil)
        #expect(remainingCats.map(\.id) == [newCat.id])

        let updatedTx = try await txRepo.fetch(id: tx.id)
        #expect(updatedTx?.categoryID == newCat.id)
    }
}
