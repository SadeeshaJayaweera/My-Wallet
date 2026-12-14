import SwiftData
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("SwiftDataAccountRepository Tests")
struct SwiftDataAccountRepositoryTests {
    @Test
    func savesFetchesReordersAndDeletesAccounts() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataAccountRepository(modelContainer: container)

        let cash = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr, sortOrder: 0)
        let bank = AccountSnapshot(
            name: "Bank",
            type: .bank,
            currency: .lkr,
            colorToken: "bankBlue",
            sortOrder: 1
        )

        try await repo.save(cash)
        try await repo.save(bank)

        let fetched = try await repo.fetchAll(includeArchived: true)
        #expect(fetched.map(\.name) == ["Cash", "Bank"])
        #expect(fetched.first(where: { $0.id == bank.id })?.colorToken == "bankBlue")

        try await repo.reorder(ids: [bank.id, cash.id])
        let reordered = try await repo.fetchAll(includeArchived: false)
        #expect(reordered.map(\.name) == ["Bank", "Cash"])

        try await repo.delete(id: cash.id)
        let missing = try await repo.fetch(id: cash.id)
        #expect(missing == nil)
    }
}
