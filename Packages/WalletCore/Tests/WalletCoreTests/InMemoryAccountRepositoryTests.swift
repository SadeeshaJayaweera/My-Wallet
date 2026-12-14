import Testing
@testable import WalletCore

@Suite("InMemoryAccountRepository Tests")
struct InMemoryAccountRepositoryTests {
    @Test
    func savesFetchesAndReordersAccounts() async throws {
        let cash = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr, sortOrder: 0)
        let bank = AccountSnapshot(name: "Bank", type: .bank, currency: .lkr, sortOrder: 1)
        let archived = AccountSnapshot(
            name: "Old",
            type: .card,
            currency: .lkr,
            sortOrder: 2,
            isArchived: true
        )

        let repo = InMemoryAccountRepository(initialAccounts: [cash, bank, archived])
        let activeOnly = try await repo.fetchAll(includeArchived: false)
        #expect(activeOnly.map(\.name) == ["Cash", "Bank"])

        let all = try await repo.fetchAll(includeArchived: true)
        #expect(all.count == 3)

        try await repo.reorder(ids: [bank.id, cash.id])
        let reordered = try await repo.fetchAll(includeArchived: false)
        #expect(reordered.map(\.name) == ["Bank", "Cash"])

        try await repo.delete(id: cash.id)
        let fetched = try await repo.fetch(id: cash.id)
        #expect(fetched == nil)
    }

    @Test
    func throwsNotFoundWhenDeletingMissingAccount() async {
        let repo = InMemoryAccountRepository()
        let missing = AccountSnapshot(name: "Missing", type: .cash, currency: .lkr)
        await #expect(throws: RepositoryError.notFound(entity: "Account", id: missing.id)) {
            try await repo.delete(id: missing.id)
        }
    }
}
