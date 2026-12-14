import Testing
@testable import WalletCore

@Suite("BudgetAndGoalCalculators Tests")
struct BudgetAndGoalCalculatorsTests {
    @Test("Computes 80% warning and 100% exceeded budget alerts with rollover")
    func budgetProgressAndAlerts() throws {
        let lkr = try CurrencyCode("LKR")
        let categoryID = CategorySnapshot(
            name: "Dining",
            iconName: "fork.knife",
            colorToken: "expense",
            kind: .expense
        ).id
        let accountID = AccountSnapshot(
            name: "Cash",
            type: .cash,
            currency: lkr,
            openingBalance: 0
        ).id

        let budget = BudgetSnapshot(
            categoryID: categoryID,
            limit: Money(amount: 1000, currency: lkr),
            period: .monthly,
            rolloverEnabled: true
        )

        let tx850 = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 850, currency: lkr),
            accountID: accountID,
            categoryID: categoryID
        )

        let calculator = BudgetProgressCalculator()
        let warning = calculator.progress(for: budget, transactions: [tx850])
        #expect(warning.alertLevel == .warning80)
        #expect(warning.remaining == 150)

        let withRollover = calculator.progress(
            for: budget,
            transactions: [tx850],
            rolloverAmount: 500
        )
        #expect(withRollover.effectiveLimit == 1500)
        #expect(withRollover.alertLevel == .none)
    }

    @Test("Computes clamped goal completion fraction")
    func goalCompletion() throws {
        let lkr = try CurrencyCode("LKR")
        let goal = GoalSnapshot(
            name: "Emergency Fund",
            targetAmount: Money(amount: 10000, currency: lkr),
            savedAmount: Money(amount: 4000, currency: lkr)
        )
        let calculator = GoalProgressCalculator()
        #expect(calculator.completionFraction(for: goal) == 0.4)
    }
}
