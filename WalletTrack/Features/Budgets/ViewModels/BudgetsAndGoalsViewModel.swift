import Foundation
import Observation
import WalletCore

/// View model managing category budgets, progress, and savings goals.
@Observable
@MainActor
public final class BudgetsAndGoalsViewModel {
    public private(set) var budgets: [BudgetSnapshot] = []
    public private(set) var goals: [GoalSnapshot] = []
    public private(set) var progressByBudgetID: [UUID: BudgetProgress] = [:]
    public private(set) var errorMessage: String?

    private let budgetRepository: BudgetRepositoryProtocol
    private let goalRepository: GoalRepositoryProtocol
    private let transactionRepository: TransactionRepositoryProtocol
    private let budgetCalculator: BudgetProgressCalculator
    private let goalCalculator: GoalProgressCalculator

    public init(
        budgetRepository: BudgetRepositoryProtocol,
        goalRepository: GoalRepositoryProtocol,
        transactionRepository: TransactionRepositoryProtocol,
        budgetCalculator: BudgetProgressCalculator = BudgetProgressCalculator(),
        goalCalculator: GoalProgressCalculator = GoalProgressCalculator()
    ) {
        self.budgetRepository = budgetRepository
        self.goalRepository = goalRepository
        self.transactionRepository = transactionRepository
        self.budgetCalculator = budgetCalculator
        self.goalCalculator = goalCalculator
    }

    /// Loads budgets, goals, and computes progress against current transactions.
    public func load() async {
        do {
            budgets = try await budgetRepository.fetchAll()
            goals = try await goalRepository.fetchAll()
            let transactions = try await transactionRepository.fetch(query: TransactionQuery())

            var map: [UUID: BudgetProgress] = [:]
            for budget in budgets {
                map[budget.id] = budgetCalculator.progress(for: budget, transactions: transactions)
            }
            progressByBudgetID = map
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Returns completion fraction (`0.0...1.0`) for a savings goal.
    public func goalFraction(for goal: GoalSnapshot) -> Double {
        goalCalculator.completionFraction(for: goal)
    }

    /// Adds a contribution to a savings goal and persists it.
    public func contribute(_ amount: Decimal, to goal: GoalSnapshot) async {
        guard amount > 0 else { return }
        var updated = goal
        updated.savedAmount = Money(
            amount: goal.savedAmount.amount + amount,
            currency: goal.savedAmount.currency
        )
        do {
            try await goalRepository.save(updated)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
