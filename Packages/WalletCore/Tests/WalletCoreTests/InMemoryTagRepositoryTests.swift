import Testing
@testable import WalletCore

@Suite("InMemoryTagRepository Tests")
struct InMemoryTagRepositoryTests {
    @Test
    func savesSortsAndDeletesTags() async throws {
        let travel = TagSnapshot(name: "Travel")
        let bills = TagSnapshot(name: "Bills")
        let repo = InMemoryTagRepository(initialTags: [travel, bills])

        let all = try await repo.fetchAll()
        #expect(all.map(\.name) == ["Bills", "Travel"])

        try await repo.delete(id: bills.id)
        let remaining = try await repo.fetchAll()
        #expect(remaining.map(\.name) == ["Travel"])
    }
}
