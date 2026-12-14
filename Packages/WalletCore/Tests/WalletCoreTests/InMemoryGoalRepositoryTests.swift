import Testing
@testable import WalletCore

@Suite("InMemoryGoalRepository Tests")
struct InMemoryGoalRepositoryTests {
    @Test
    func savesSortsAndDeletesGoals() async throws {
        let vacation = GoalSnapshot(
            name: "Vacation",
            targetAmount: Money(amount: 100_000, currency: .lkr),
            savedAmount: Money(amount: 20000, currency: .lkr)
        )
        let emergency = GoalSnapshot(
            name: "Emergency",
            targetAmount: Money(amount: 500_000, currency: .lkr),
            savedAmount: Money(amount: 100_000, currency: .lkr)
        )

        let repo = InMemoryGoalRepository(initialGoals: [vacation, emergency])
        let all = try await repo.fetchAll()
        #expect(all.map(\.name) == ["Emergency", "Vacation"])

        try await repo.delete(id: vacation.id)
        let fetched = try await repo.fetch(id: vacation.id)
        #expect(fetched == nil)
    }
}
