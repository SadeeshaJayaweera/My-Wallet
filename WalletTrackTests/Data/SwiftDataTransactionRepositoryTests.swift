import SwiftData
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("SwiftDataTransactionRepository Tests")
struct SwiftDataTransactionRepositoryTests {
    @Test
    func savesQueriesCountsAndDeletesTransactions() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataTransactionRepository(modelContainer: container)
        let account = AccountSnapshot(name: "Bank", type: .bank, currency: .lkr)

        let tx1 = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 1500, currency: .lkr),
            accountID: account.id,
            merchant: "Cargills",
            needsReview: true
        )
        let tx2 = TransactionSnapshot(
            kind: .income,
            money: Money(amount: 75000, currency: .lkr),
            accountID: account.id,
            merchant: "Salary",
            needsReview: false
        )

        try await repo.save(tx1)
        try await repo.save(tx2)

        let expenses = try await repo.fetch(query: TransactionQuery(kind: .expense))
        #expect(expenses.map(\.id) == [tx1.id])

        let total = try await repo.count(query: TransactionQuery())
        #expect(total == 2)

        try await repo.delete(id: tx1.id)
        let remaining = try await repo.count(query: TransactionQuery())
        #expect(remaining == 1)
    }
}
