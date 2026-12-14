import Testing
@testable import WalletCore

@Suite("InMemoryTransactionRepository Tests")
struct InMemoryTransactionRepositoryTests {
    @Test
    func filtersByKindSearchReviewAndPagination() async throws {
        let account = AccountSnapshot(name: "Bank", type: .bank, currency: .lkr)
        let food = CategorySnapshot(
            name: "Food",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense
        )
        let salary = CategorySnapshot(
            name: "Salary",
            iconName: "banknote",
            colorToken: "incomeGreen",
            kind: .income
        )

        let tx1 = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 1200, currency: .lkr),
            accountID: account.id,
            categoryID: food.id,
            merchant: "Keells Supermarket",
            needsReview: true
        )
        let tx2 = TransactionSnapshot(
            kind: .income,
            money: Money(amount: 50000, currency: .lkr),
            accountID: account.id,
            categoryID: salary.id,
            merchant: "Employer",
            needsReview: false
        )

        let repo = InMemoryTransactionRepository(initialTransactions: [tx1, tx2])

        let expenses = try await repo.fetch(query: TransactionQuery(kind: .expense))
        #expect(expenses.count == 1)
        #expect(expenses.first?.id == tx1.id)

        let reviewOnly = try await repo.fetch(query: TransactionQuery(needsReviewOnly: true))
        #expect(reviewOnly.map(\.id) == [tx1.id])

        let search = try await repo.fetch(query: TransactionQuery(searchText: "keells"))
        #expect(search.map(\.id) == [tx1.id])

        let total = try await repo.count(query: TransactionQuery())
        #expect(total == 2)

        let paged = try await repo.fetch(query: TransactionQuery(limit: 1, offset: 1))
        #expect(paged.count == 1)
    }

    @Test
    func deletesExistingTransactionAndThrowsOnMissing() async throws {
        let account = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        let tx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 100, currency: .lkr),
            accountID: account.id
        )
        let repo = InMemoryTransactionRepository(initialTransactions: [tx])

        try await repo.delete(id: tx.id)
        let fetched = try await repo.fetch(id: tx.id)
        #expect(fetched == nil)

        await #expect(throws: RepositoryError.notFound(entity: "Transaction", id: tx.id)) {
            try await repo.delete(id: tx.id)
        }
    }
}
