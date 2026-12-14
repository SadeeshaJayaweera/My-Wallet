import Testing
@testable import WalletCore

@Suite("Performance & Scale Tests")
struct PerformanceScaleTests {
    @Test("Aggregates and groups 10,000 transactions without precision loss")
    func tenThousandTransactions() throws {
        let lkr = try CurrencyCode("LKR")
        let accountID = AccountSnapshot(name: "Cash", type: .cash, currency: lkr, openingBalance: 0)
            .id
        let foodID = CategorySnapshot(
            name: "Food",
            iconName: "fork.knife",
            colorToken: "expense",
            kind: .expense
        ).id

        let transactions = (0 ..< 10000).map { idx in
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: .init(idx % 100 + 1), currency: lkr),
                accountID: accountID,
                categoryID: foodID,
                merchant: "Merchant \(idx % 20)"
            )
        }

        let aggregator = AnalyticsAggregator()
        let summary = aggregator.incomeVsExpense(from: transactions)
        #expect(summary.expense == 505_000)

        let top = aggregator.topMerchants(from: transactions, limit: 5)
        #expect(top.count == 5)
    }
}
