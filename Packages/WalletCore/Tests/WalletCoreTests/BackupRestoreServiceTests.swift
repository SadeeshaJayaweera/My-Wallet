import Testing
@testable import WalletCore

@Suite("BackupRestoreService Tests")
struct BackupRestoreServiceTests {
    @Test("Restores all entities and skips duplicates on second run")
    func restoreAndIdempotency() async throws {
        let lkr = try CurrencyCode("LKR")
        let account = AccountSnapshot(name: "Savings", type: .bank, currency: lkr)
        let category = CategorySnapshot(
            name: "Food",
            iconName: "fork.knife",
            colorToken: "expense",
            kind: .expense
        )
        let tag = TagSnapshot(name: "Weekly")
        let tx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 1200, currency: lkr),
            accountID: account.id,
            categoryID: category.id,
            tagIDs: [tag.id],
            merchant: "Keells"
        )
        let archive = try BackupArchive.makeV2(
            accounts: [account],
            categories: [category],
            transactions: [tx],
            tags: [tag]
        )

        let service = makeEmptyService()

        let preview = try await service.preview(for: archive)
        #expect(preview.newAccounts == 1)
        #expect(preview.newTransactions == 1)
        #expect(preview.duplicateTransactions == 0)

        let first = try await service.restore(archive: archive)
        #expect(first.importedAccounts == 1)
        #expect(first.importedCategories == 1)
        #expect(first.importedTags == 1)
        #expect(first.importedTransactions == 1)
        #expect(first.skippedDuplicates == 0)

        let second = try await service.restore(archive: archive)
        #expect(second.importedAccounts == 0)
        #expect(second.importedTransactions == 0)
        #expect(second.skippedDuplicates == 4)
    }

    private func makeEmptyService() -> BackupRestoreService {
        BackupRestoreService(
            accountRepository: InMemoryAccountRepository(),
            categoryRepository: InMemoryCategoryRepository(),
            tagRepository: InMemoryTagRepository(),
            transactionRepository: InMemoryTransactionRepository(),
            budgetRepository: InMemoryBudgetRepository(),
            goalRepository: InMemoryGoalRepository(),
            recurringRuleRepository: InMemoryRecurringRuleRepository(),
            parsedMessageRepository: InMemoryParsedMessageRepository(),
            currencySettingsStore: InMemoryCurrencySettingsStore()
        )
    }

    @Test("Decodes encrypted backup with valid passphrase and rejects wrong one")
    func encryptedDecode() throws {
        let lkr = try CurrencyCode("LKR")
        let archive = try BackupArchive.makeV2(
            accounts: [AccountSnapshot(name: "Bank", type: .bank, currency: lkr)],
            categories: [],
            transactions: []
        )
        let exporter = TransactionExporter()
        let encrypted = try BackupEncryptor().encrypt(
            exporter.encodeBackup(archive),
            passphrase: "strong-test-passphrase"
        )

        let service = BackupRestoreService(
            accountRepository: InMemoryAccountRepository(),
            categoryRepository: InMemoryCategoryRepository(),
            tagRepository: InMemoryTagRepository(),
            transactionRepository: InMemoryTransactionRepository(),
            budgetRepository: InMemoryBudgetRepository(),
            goalRepository: InMemoryGoalRepository(),
            recurringRuleRepository: InMemoryRecurringRuleRepository(),
            parsedMessageRepository: InMemoryParsedMessageRepository(),
            currencySettingsStore: InMemoryCurrencySettingsStore()
        )

        let decoded = try service.decodeArchive(
            from: encrypted,
            passphrase: "strong-test-passphrase"
        )
        #expect(decoded.accounts.first?.name == "Bank")

        #expect(throws: BackupCryptoError.decryptionFailed) {
            _ = try service.decodeArchive(from: encrypted, passphrase: "wrong-passphrase")
        }
    }
}
