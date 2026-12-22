import Foundation

/// Outcome summary of a completed backup restore operation.
public struct BackupRestoreResult: Sendable, Equatable {
    public let importedAccounts: Int
    public let importedCategories: Int
    public let importedTags: Int
    public let importedTransactions: Int
    public let importedBudgets: Int
    public let importedGoals: Int
    public let importedRecurringRules: Int
    public let importedParsedMessages: Int
    public let skippedDuplicates: Int

    public init(
        importedAccounts: Int,
        importedCategories: Int,
        importedTags: Int,
        importedTransactions: Int,
        importedBudgets: Int,
        importedGoals: Int,
        importedRecurringRules: Int,
        importedParsedMessages: Int,
        skippedDuplicates: Int
    ) {
        self.importedAccounts = importedAccounts
        self.importedCategories = importedCategories
        self.importedTags = importedTags
        self.importedTransactions = importedTransactions
        self.importedBudgets = importedBudgets
        self.importedGoals = importedGoals
        self.importedRecurringRules = importedRecurringRules
        self.importedParsedMessages = importedParsedMessages
        self.skippedDuplicates = skippedDuplicates
    }
}

/// Validates, previews, and executes duplicate-safe backup restores with best-effort rollback.
public struct BackupRestoreService: Sendable {
    private let accountRepository: any AccountRepositoryProtocol
    private let categoryRepository: any CategoryRepositoryProtocol
    private let tagRepository: any TagRepositoryProtocol
    private let transactionRepository: any TransactionRepositoryProtocol
    private let budgetRepository: any BudgetRepositoryProtocol
    private let goalRepository: any GoalRepositoryProtocol
    private let recurringRuleRepository: any RecurringRuleRepositoryProtocol
    private let parsedMessageRepository: any ParsedMessageRepositoryProtocol
    private let currencySettingsStore: any CurrencySettingsStoreProtocol
    private let exporter: TransactionExporter
    private let encryptor: BackupEncryptor

    public init(
        accountRepository: any AccountRepositoryProtocol,
        categoryRepository: any CategoryRepositoryProtocol,
        tagRepository: any TagRepositoryProtocol,
        transactionRepository: any TransactionRepositoryProtocol,
        budgetRepository: any BudgetRepositoryProtocol,
        goalRepository: any GoalRepositoryProtocol,
        recurringRuleRepository: any RecurringRuleRepositoryProtocol,
        parsedMessageRepository: any ParsedMessageRepositoryProtocol,
        currencySettingsStore: any CurrencySettingsStoreProtocol,
        exporter: TransactionExporter = TransactionExporter(),
        encryptor: BackupEncryptor = BackupEncryptor()
    ) {
        self.accountRepository = accountRepository
        self.categoryRepository = categoryRepository
        self.tagRepository = tagRepository
        self.transactionRepository = transactionRepository
        self.budgetRepository = budgetRepository
        self.goalRepository = goalRepository
        self.recurringRuleRepository = recurringRuleRepository
        self.parsedMessageRepository = parsedMessageRepository
        self.currencySettingsStore = currencySettingsStore
        self.exporter = exporter
        self.encryptor = encryptor
    }

    /// Decodes a plaintext or AES-GCM encrypted backup file and verifies integrity.
    public func decodeArchive(from data: Data, passphrase: String? = nil) throws -> BackupArchive {
        if let passphrase, !passphrase.isEmpty {
            let plaintext = try encryptor.decrypt(data, passphrase: passphrase)
            return try exporter.decodeBackup(plaintext)
        }
        return try exporter.decodeBackup(data)
    }

    /// Computes a non-destructive preview comparing `archive` against existing repository IDs.
    public func preview(for archive: BackupArchive) async throws -> BackupRestorePreview {
        let existingAccounts = try await Set(
            accountRepository.fetchAll(includeArchived: true).map(\.id)
        )
        let existingTransactions = try await Set(
            transactionRepository.fetch(query: TransactionQuery()).map(\.id)
        )
        return exporter.restorePreview(
            archive: archive,
            existingAccountIDs: existingAccounts,
            existingTransactionIDs: existingTransactions
        )
    }

    /// Restores non-duplicate records from `archive`, rolling back inserted rows on failure.
    public func restore(archive: BackupArchive) async throws -> BackupRestoreResult {
        try exporter.validateBackup(archive)

        let previousSettings = currencySettingsStore.load()
        var inserted = InsertedIDs()
        var skipped = 0

        do {
            skipped += try await restoreCoreEntities(from: archive, inserted: &inserted)
            skipped += try await restorePlanningEntities(from: archive, inserted: &inserted)
            if let settings = archive.currencySettings {
                currencySettingsStore.save(settings)
            }
        } catch {
            await rollback(inserted: inserted, previousSettings: previousSettings)
            throw error
        }

        return inserted.toResult(skippedDuplicates: skipped)
    }

    private func restoreCoreEntities(
        from archive: BackupArchive,
        inserted: inout InsertedIDs
    ) async throws -> Int {
        var skipped = 0
        let existingAccounts = try await Set(
            accountRepository.fetchAll(includeArchived: true).map(\.id)
        )
        skipped += try await insertUnique(
            archive.accounts,
            existing: existingAccounts,
            inserted: &inserted.accounts,
            save: { try await accountRepository.save($0) }
        )

        let existingCategories = try await Set(
            categoryRepository.fetchAll(kind: nil).map(\.id)
        )
        skipped += try await insertUnique(
            archive.categories,
            existing: existingCategories,
            inserted: &inserted.categories,
            save: { try await categoryRepository.save($0) }
        )

        let existingTags = try await Set(tagRepository.fetchAll().map(\.id))
        skipped += try await insertUnique(
            archive.tags,
            existing: existingTags,
            inserted: &inserted.tags,
            save: { try await tagRepository.save($0) }
        )

        let existingTransactions = try await Set(
            transactionRepository.fetch(query: TransactionQuery()).map(\.id)
        )
        skipped += try await insertUnique(
            archive.transactions,
            existing: existingTransactions,
            inserted: &inserted.transactions,
            save: { try await transactionRepository.save($0) }
        )
        return skipped
    }

    private func restorePlanningEntities(
        from archive: BackupArchive,
        inserted: inout InsertedIDs
    ) async throws -> Int {
        var skipped = 0
        let existingBudgets = try await Set(budgetRepository.fetchAll().map(\.id))
        skipped += try await insertUnique(
            archive.budgets,
            existing: existingBudgets,
            inserted: &inserted.budgets,
            save: { try await budgetRepository.save($0) }
        )

        let existingGoals = try await Set(goalRepository.fetchAll().map(\.id))
        skipped += try await insertUnique(
            archive.goals,
            existing: existingGoals,
            inserted: &inserted.goals,
            save: { try await goalRepository.save($0) }
        )

        let existingRules = try await Set(
            recurringRuleRepository.fetchAll(activeOnly: false).map(\.id)
        )
        skipped += try await insertUnique(
            archive.recurringRules,
            existing: existingRules,
            inserted: &inserted.rules,
            save: { try await recurringRuleRepository.save($0) }
        )

        let existingMessages = try await Set(
            parsedMessageRepository.fetchAll(status: nil).map(\.id)
        )
        skipped += try await insertUnique(
            archive.parsedMessages,
            existing: existingMessages,
            inserted: &inserted.messages,
            save: { try await parsedMessageRepository.save($0) }
        )
        return skipped
    }

    private func insertUnique<T: Identifiable>(
        _ items: [T],
        existing: Set<UUID>,
        inserted: inout [UUID],
        save: (T) async throws -> Void
    ) async throws -> Int where T.ID == UUID {
        var skipped = 0
        for item in items {
            if existing.contains(item.id) {
                skipped += 1
                continue
            }
            try await save(item)
            inserted.append(item.id)
        }
        return skipped
    }

    private func rollback(inserted: InsertedIDs, previousSettings: CurrencySettings) async {
        for id in inserted.messages {
            try? await parsedMessageRepository.delete(id: id)
        }
        for id in inserted.rules {
            try? await recurringRuleRepository.delete(id: id)
        }
        for id in inserted.goals {
            try? await goalRepository.delete(id: id)
        }
        for id in inserted.budgets {
            try? await budgetRepository.delete(id: id)
        }
        for id in inserted.transactions {
            try? await transactionRepository.delete(id: id)
        }
        for id in inserted.tags {
            try? await tagRepository.delete(id: id)
        }
        for id in inserted.categories {
            try? await categoryRepository.delete(id: id)
        }
        for id in inserted.accounts {
            try? await accountRepository.delete(id: id)
        }
        currencySettingsStore.save(previousSettings)
    }
}

private struct InsertedIDs {
    var accounts: [UUID] = []
    var categories: [UUID] = []
    var tags: [UUID] = []
    var transactions: [UUID] = []
    var budgets: [UUID] = []
    var goals: [UUID] = []
    var rules: [UUID] = []
    var messages: [UUID] = []

    func toResult(skippedDuplicates: Int) -> BackupRestoreResult {
        BackupRestoreResult(
            importedAccounts: accounts.count,
            importedCategories: categories.count,
            importedTags: tags.count,
            importedTransactions: transactions.count,
            importedBudgets: budgets.count,
            importedGoals: goals.count,
            importedRecurringRules: rules.count,
            importedParsedMessages: messages.count,
            skippedDuplicates: skippedDuplicates
        )
    }
}
