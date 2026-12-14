import Testing
@testable import WalletCore

@Suite("DataSeeder Tests")
struct DataSeederTests {
    @Test
    func seedsOnceAndIsIdempotent() async throws {
        let accounts = InMemoryAccountRepository()
        let categories = InMemoryCategoryRepository()
        let settings = InMemoryCurrencySettingsStore(
            initialSettings: CurrencySettings(defaultCurrency: .usd)
        )
        let seeder = DataSeeder(
            accountRepository: accounts,
            categoryRepository: categories,
            settingsStore: settings
        )

        try await seeder.seedIfNeeded()
        let firstAccounts = try await accounts.fetchAll(includeArchived: true)
        let firstCategories = try await categories.fetchAll(kind: nil)

        #expect(firstAccounts.count == 2)
        #expect(firstAccounts.allSatisfy { $0.currency == .usd })
        #expect(firstCategories.count == 5)

        try await seeder.seedIfNeeded()
        let secondAccounts = try await accounts.fetchAll(includeArchived: true)
        let secondCategories = try await categories.fetchAll(kind: nil)
        #expect(secondAccounts.count == 2)
        #expect(secondCategories.count == 5)
    }
}
