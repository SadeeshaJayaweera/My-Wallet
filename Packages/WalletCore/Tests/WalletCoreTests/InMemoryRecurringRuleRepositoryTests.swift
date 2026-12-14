import Testing
@testable import WalletCore

@Suite("InMemoryRecurringRuleRepository Tests")
struct InMemoryRecurringRuleRepositoryTests {
    @Test
    func filtersActiveRulesAndDeletesRule() async throws {
        let account = AccountSnapshot(name: "Bank", type: .bank, currency: .lkr)
        let active = RecurringRuleSnapshot(
            title: "Rent",
            amount: Money(amount: 45000, currency: .lkr),
            kind: .expense,
            frequency: .monthly,
            nextDueDate: .now,
            accountID: account.id,
            isActive: true
        )
        let paused = RecurringRuleSnapshot(
            title: "Gym",
            amount: Money(amount: 5000, currency: .lkr),
            kind: .expense,
            frequency: .monthly,
            nextDueDate: .now,
            accountID: account.id,
            isActive: false
        )

        let repo = InMemoryRecurringRuleRepository(initialRules: [active, paused])
        let activeOnly = try await repo.fetchAll(activeOnly: true)
        #expect(activeOnly.map(\.title) == ["Rent"])

        let all = try await repo.fetchAll(activeOnly: false)
        #expect(all.count == 2)

        try await repo.delete(id: active.id)
        let fetched = try await repo.fetch(id: active.id)
        #expect(fetched == nil)
    }
}
