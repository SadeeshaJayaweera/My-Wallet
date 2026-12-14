import Testing
@testable import WalletCore

@Suite("Advanced Features Tests")
struct AdvancedFeaturesTests {
    @Test("SpendingInsightsEngine computes burn rate, projection, and MoM delta")
    func spendingInsights() {
        let engine = SpendingInsightsEngine()
        let insights = engine.compute(
            currentPeriodExpense: 15000,
            previousPeriodExpense: 10000,
            daysElapsed: 15,
            totalDaysInPeriod: 30
        )
        #expect(insights.dailyBurnRate == 1000)
        #expect(insights.projectedMonthTotal == 30000)
        #expect(insights.monthOverMonthDeltaPercent == 50.0)
    }

    @Test("SplitTransactionAllocator validates exact positive sum")
    func splitValidation() {
        let allocator = SplitTransactionAllocator()
        let catA = CategorySnapshot(
            name: "Groceries",
            iconName: "cart",
            colorToken: "expense",
            kind: .expense
        ).id
        let catB = CategorySnapshot(
            name: "Household",
            iconName: "house",
            colorToken: "expense",
            kind: .expense
        ).id

        let valid = [
            SplitLine(categoryID: catA, amount: 1500),
            SplitLine(categoryID: catB, amount: 500)
        ]
        #expect(allocator.isValid(splits: valid, total: 2000))
        #expect(!allocator.isValid(splits: valid, total: 2500))
    }

    @Test("NetWorthCalculator separates assets, liabilities, and card utilization")
    func netWorthAndUtilization() {
        let calculator = NetWorthCalculator()
        let summary = calculator.summarize(
            accountBalances: [
                (.bank, 200_000),
                (.cash, 20000),
                (.card, -15000)
            ]
        )
        #expect(summary.assets == 220_000)
        #expect(summary.liabilities == 15000)
        #expect(summary.netWorth == 205_000)
        #expect(calculator.cardUtilizationPercent(used: 25000, creditLimit: 100_000) == 25.0)
    }
}
