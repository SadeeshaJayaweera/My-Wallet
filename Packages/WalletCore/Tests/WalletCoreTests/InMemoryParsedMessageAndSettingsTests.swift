import Testing
@testable import WalletCore

@Suite("InMemoryParsedMessageAndSettings Tests")
struct InMemoryParsedMessageAndSettingsTests {
    @Test
    func filtersParsedMessagesByStatus() async throws {
        let pending = ParsedMessageSnapshot(
            senderID: "COMB",
            confidence: 0.65,
            status: .pendingReview
        )
        let confirmed = ParsedMessageSnapshot(
            senderID: "HNB",
            confidence: 0.95,
            status: .confirmed
        )

        let repo = InMemoryParsedMessageRepository(initialMessages: [pending, confirmed])
        let reviewQueue = try await repo.fetchAll(status: .pendingReview)
        #expect(reviewQueue.map(\.senderID) == ["COMB"])

        try await repo.delete(id: pending.id)
        let fetched = try await repo.fetch(id: pending.id)
        #expect(fetched == nil)
    }

    @Test
    func currencySettingsStoreSavesAndLoadsPreferences() {
        let store = InMemoryCurrencySettingsStore()
        #expect(store.load().defaultCurrency == .lkr)

        let updated = CurrencySettings(
            defaultCurrency: .usd,
            localeIdentifier: "en_US",
            showDecimals: false,
            firstDayOfMonth: 15
        )
        store.save(updated)
        #expect(store.load() == updated)
    }
}
