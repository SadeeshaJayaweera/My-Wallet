import Foundation

/// Seeds default accounts and categories once when the repositories are empty.
public actor DataSeeder {
    private let accountRepository: any AccountRepositoryProtocol
    private let categoryRepository: any CategoryRepositoryProtocol
    private let settingsStore: any CurrencySettingsStoreProtocol

    /// Creates a data seeder with the required repositories.
    public init(
        accountRepository: any AccountRepositoryProtocol,
        categoryRepository: any CategoryRepositoryProtocol,
        settingsStore: any CurrencySettingsStoreProtocol
    ) {
        self.accountRepository = accountRepository
        self.categoryRepository = categoryRepository
        self.settingsStore = settingsStore
    }

    /// Seeds default accounts and categories if none exist yet.
    public func seedIfNeeded() async throws {
        let currency = settingsStore.load().defaultCurrency

        let existingAccounts = try await accountRepository.fetchAll(includeArchived: true)
        if existingAccounts.isEmpty {
            for account in DefaultSeedData.accounts(currency: currency) {
                try await accountRepository.save(account)
            }
        }

        let existingCategories = try await categoryRepository.fetchAll(kind: nil)
        if existingCategories.isEmpty {
            for category in DefaultSeedData.categories() {
                try await categoryRepository.save(category)
            }
        }
    }
}
