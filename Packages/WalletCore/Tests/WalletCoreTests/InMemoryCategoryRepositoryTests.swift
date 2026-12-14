import Testing
@testable import WalletCore

@Suite("InMemoryCategoryRepository Tests")
struct InMemoryCategoryRepositoryTests {
    @Test
    func filtersByKindAndSortsByOrder() async throws {
        let groceries = CategorySnapshot(
            name: "Groceries",
            iconName: "cart",
            colorToken: "expenseRed",
            kind: .expense,
            sortOrder: 1
        )
        let dining = CategorySnapshot(
            name: "Dining",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense,
            sortOrder: 0
        )
        let salary = CategorySnapshot(
            name: "Salary",
            iconName: "banknote",
            colorToken: "incomeGreen",
            kind: .income,
            sortOrder: 0
        )

        let repo = InMemoryCategoryRepository(initialCategories: [groceries, dining, salary])
        let expenses = try await repo.fetchAll(kind: .expense)
        #expect(expenses.map(\.name) == ["Dining", "Groceries"])

        let all = try await repo.fetchAll(kind: nil)
        #expect(all.count == 3)

        try await repo.delete(id: salary.id)
        let fetched = try await repo.fetch(id: salary.id)
        #expect(fetched == nil)
    }
}
