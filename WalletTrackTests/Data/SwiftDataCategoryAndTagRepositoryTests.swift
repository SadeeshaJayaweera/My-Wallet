import SwiftData
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("SwiftDataCategoryAndTagRepository Tests")
struct SwiftDataCategoryAndTagRepositoryTests {
    @Test
    func savesFiltersAndDeletesCategories() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataCategoryRepository(modelContainer: container)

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

        try await repo.save(food)
        try await repo.save(salary)

        let expenses = try await repo.fetchAll(kind: .expense)
        #expect(expenses.map(\.name) == ["Food"])

        try await repo.delete(id: food.id)
        let all = try await repo.fetchAll(kind: nil)
        #expect(all.map(\.name) == ["Salary"])
    }

    @Test
    func savesSortsAndDeletesTags() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataTagRepository(modelContainer: container)

        let travel = TagSnapshot(name: "Travel")
        let bills = TagSnapshot(name: "Bills")

        try await repo.save(travel)
        try await repo.save(bills)

        let all = try await repo.fetchAll()
        #expect(all.map(\.name) == ["Bills", "Travel"])

        try await repo.delete(id: bills.id)
        let remaining = try await repo.fetchAll()
        #expect(remaining.map(\.name) == ["Travel"])
    }
}
