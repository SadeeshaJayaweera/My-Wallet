import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("RecurringViewModel Tests")
struct RecurringViewModelTests {
    @Test("Loads recurring rules and detects subscriptions")
    @MainActor
    func loadRecurringAndSubscriptions() async throws {
        let lkr = try CurrencyCode("LKR")
        let ruleRepo = InMemoryRecurringRuleRepository()
        let txRepo = InMemoryTransactionRepository()
        let accountID = AccountSnapshot(name: "Card", type: .card, currency: lkr, openingBalance: 0)
            .id

        try await txRepo.save(
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 999, currency: lkr),
                accountID: accountID,
                merchant: "Spotify"
            )
        )
        try await txRepo.save(
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 999, currency: lkr),
                accountID: accountID,
                merchant: "Spotify"
            )
        )

        let viewModel = RecurringViewModel(
            ruleRepository: ruleRepo,
            transactionRepository: txRepo
        )
        await viewModel.load()
        #expect(viewModel.detectedSubscriptions.first?.merchant == "Spotify")
    }
}
