import Foundation
import Observation
import SwiftData
import WalletCore

/// Dependency container holding all app repositories and services.
@MainActor
@Observable
public final class AppDependencies {
    public let modelContainer: ModelContainer
    public let accountRepository: any AccountRepositoryProtocol
    public let transactionRepository: any TransactionRepositoryProtocol
    public let categoryRepository: any CategoryRepositoryProtocol
    public let tagRepository: any TagRepositoryProtocol
    public let budgetRepository: any BudgetRepositoryProtocol
    public let goalRepository: any GoalRepositoryProtocol
    public let recurringRuleRepository: any RecurringRuleRepositoryProtocol
    public let parsedMessageRepository: any ParsedMessageRepositoryProtocol
    public let currencySettingsStore: any CurrencySettingsStoreProtocol
    public let dataSeeder: DataSeeder

    /// Creates live SwiftData-backed dependencies.
    public init(inMemory: Bool = false) throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: inMemory)
        modelContainer = container
        let accounts = SwiftDataAccountRepository(modelContainer: container)
        let categories = SwiftDataCategoryRepository(modelContainer: container)
        let settings = UserDefaultsCurrencySettingsStore()

        accountRepository = accounts
        transactionRepository = SwiftDataTransactionRepository(modelContainer: container)
        categoryRepository = categories
        tagRepository = SwiftDataTagRepository(modelContainer: container)
        budgetRepository = SwiftDataBudgetRepository(modelContainer: container)
        goalRepository = SwiftDataGoalRepository(modelContainer: container)
        recurringRuleRepository = SwiftDataRecurringRuleRepository(modelContainer: container)
        parsedMessageRepository = SwiftDataParsedMessageRepository(modelContainer: container)
        currencySettingsStore = settings
        dataSeeder = DataSeeder(
            accountRepository: accounts,
            categoryRepository: categories,
            settingsStore: settings
        )
    }
}
