import Testing
@testable import WalletCore

@Suite("InMemoryBudgetRepository Tests")
struct InMemoryBudgetRepositoryTests {
    @Test
    func fetchesByCategoryAndDeletesBudget() async throws {
        let food = CategorySnapshot(
            name: "Food",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense
        )
        let budget = BudgetSnapshot(
            categoryID: food.id,
            limit: Money(amount: 25000, currency: .lkr),
            period: .monthly
        )

        let repo = InMemoryBudgetRepository(initialBudgets: [budget])
        let byCategory = try await repo.fetch(forCategoryID: food.id)
        #expect(byCategory?.id == budget.id)

        try await repo.delete(id: budget.id)
        let all = try await repo.fetchAll()
        #expect(all.isEmpty)
    }
}
