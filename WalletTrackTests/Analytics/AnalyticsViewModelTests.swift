import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("AnalyticsViewModel Tests")
struct AnalyticsViewModelTests {
    @Test("Loads transactions and computes cashflow and top merchants")
    @MainActor
    func loadAnalytics() async throws {
        let lkr = try CurrencyCode("LKR")
        let repo = InMemoryTransactionRepository()
        let accountID = AccountSnapshot(name: "Cash", type: .cash, currency: lkr, openingBalance: 0)
            .id
        try await repo.save(
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 750, currency: lkr),
                accountID: accountID,
                merchant: "Uber"
            )
        )

        let viewModel = AnalyticsViewModel(transactionRepository: repo)
        await viewModel.load()
        #expect(viewModel.cashflow.expense == 750)
        #expect(viewModel.topMerchants.first?.merchant == "Uber")
    }
}
