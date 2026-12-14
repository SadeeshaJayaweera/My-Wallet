import Foundation
import SwiftData
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("SwiftDataBudgetAndGoalRepository Tests")
struct SwiftDataBudgetAndGoalRepositoryTests {
    @Test
    func savesFetchesAndDeletesBudgets() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataBudgetRepository(modelContainer: container)
        let categoryID = UUID()

        let budget = BudgetSnapshot(
            categoryID: categoryID,
            limit: Money(amount: 30000, currency: .lkr),
            period: .monthly
        )

        try await repo.save(budget)
        let fetched = try await repo.fetch(forCategoryID: categoryID)
        #expect(fetched?.id == budget.id)

        try await repo.delete(id: budget.id)
        let all = try await repo.fetchAll()
        #expect(all.isEmpty)
    }

    @Test
    func savesSortsAndDeletesGoals() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataGoalRepository(modelContainer: container)

        let vacation = GoalSnapshot(
            name: "Vacation",
            targetAmount: Money(amount: 100_000, currency: .lkr),
            savedAmount: Money(amount: 10000, currency: .lkr)
        )
        let emergency = GoalSnapshot(
            name: "Emergency",
            targetAmount: Money(amount: 500_000, currency: .lkr),
            savedAmount: Money(amount: 50000, currency: .lkr)
        )

        try await repo.save(vacation)
        try await repo.save(emergency)

        let all = try await repo.fetchAll()
        #expect(all.map(\.name) == ["Emergency", "Vacation"])

        try await repo.delete(id: vacation.id)
        let remaining = try await repo.fetchAll()
        #expect(remaining.map(\.name) == ["Emergency"])
    }
}
