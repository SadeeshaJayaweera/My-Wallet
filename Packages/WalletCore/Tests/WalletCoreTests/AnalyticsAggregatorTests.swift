import Testing
@testable import WalletCore

@Suite("AnalyticsAggregator Tests")
struct AnalyticsAggregatorTests {
    @Test("Aggregates category spend, income vs expense, and top merchants")
    func aggregatesTransactions() throws {
        let lkr = try CurrencyCode("LKR")
        let accountID = AccountSnapshot(name: "Cash", type: .cash, currency: lkr, openingBalance: 0)
            .id
        let foodID = CategorySnapshot(
            name: "Food",
            iconName: "fork.knife",
            colorToken: "expense",
            kind: .expense
        ).id
        let salaryID = CategorySnapshot(
            name: "Salary",
            iconName: "banknote",
            colorToken: "income",
            kind: .income
        ).id

        let txs = [
            TransactionSnapshot(
                kind: .income,
                money: Money(amount: 5000, currency: lkr),
                accountID: accountID,
                categoryID: salaryID
            ),
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 1200, currency: lkr),
                accountID: accountID,
                categoryID: foodID,
                merchant: "Keells"
            ),
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 300, currency: lkr),
                accountID: accountID,
                categoryID: foodID,
                merchant: "Keells"
            )
        ]

        let aggregator = AnalyticsAggregator()
        let byCategory = aggregator.spendingByCategory(from: txs)
        #expect(byCategory.count == 1)
        #expect(byCategory.first?.total == 1500)

        let summary = aggregator.incomeVsExpense(from: txs)
        #expect(summary.income == 5000)
        #expect(summary.expense == 1500)
        #expect(summary.net == 3500)

        let top = aggregator.topMerchants(from: txs)
        #expect(top.first?.merchant == "Keells")
        #expect(top.first?.count == 2)
    }
}
