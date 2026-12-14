import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("BudgetsAndGoalsViewModel Tests")
struct BudgetsAndGoalsViewModelTests {
    @Test("Loads budgets, computes progress, and records goal contributions")
    @MainActor
    func loadAndContribute() async throws {
        let lkr = try CurrencyCode("LKR")
        let budgetRepo = InMemoryBudgetRepository()
        let goalRepo = InMemoryGoalRepository()
        let txRepo = InMemoryTransactionRepository()

        let goal = GoalSnapshot(
            name: "Laptop",
            targetAmount: Money(amount: 1000, currency: lkr),
            savedAmount: Money(amount: 200, currency: lkr)
        )
        try await goalRepo.save(goal)

        let viewModel = BudgetsAndGoalsViewModel(
            budgetRepository: budgetRepo,
            goalRepository: goalRepo,
            transactionRepository: txRepo
        )
        await viewModel.load()
        #expect(viewModel.goals.count == 1)
        #expect(viewModel.goalFraction(for: goal) == 0.2)

        await viewModel.contribute(300, to: goal)
        #expect(viewModel.goals.first?.savedAmount.amount == 500)
    }
}
