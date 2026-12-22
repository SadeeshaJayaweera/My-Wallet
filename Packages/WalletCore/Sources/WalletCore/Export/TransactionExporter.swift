import CryptoKit
import Foundation

/// Full offline backup archive of WalletTrack domain snapshots.
///
/// Schema version 1 stored accounts, categories, and transactions only.
/// Schema version 2 adds tags, budgets, goals, recurring rules, parsed messages,
/// currency settings, and a SHA-256 content digest for integrity verification.
public struct BackupArchive: Codable, Sendable, Equatable {
    public static let currentSchemaVersion = 2

    public let schemaVersion: Int
    public let exportedAt: Date
    public let accounts: [AccountSnapshot]
    public let categories: [CategorySnapshot]
    public let transactions: [TransactionSnapshot]
    public let tags: [TagSnapshot]
    public let budgets: [BudgetSnapshot]
    public let goals: [GoalSnapshot]
    public let recurringRules: [RecurringRuleSnapshot]
    public let parsedMessages: [ParsedMessageSnapshot]
    public let currencySettings: CurrencySettings?
    public let contentDigestSHA256: String?

    public init(
        schemaVersion: Int = 1,
        exportedAt: Date = Date(),
        accounts: [AccountSnapshot],
        categories: [CategorySnapshot],
        transactions: [TransactionSnapshot],
        tags: [TagSnapshot] = [],
        budgets: [BudgetSnapshot] = [],
        goals: [GoalSnapshot] = [],
        recurringRules: [RecurringRuleSnapshot] = [],
        parsedMessages: [ParsedMessageSnapshot] = [],
        currencySettings: CurrencySettings? = nil,
        contentDigestSHA256: String? = nil
    ) {
        self.schemaVersion = schemaVersion
        self.exportedAt = exportedAt
        self.accounts = accounts
        self.categories = categories
        self.transactions = transactions
        self.tags = tags
        self.budgets = budgets
        self.goals = goals
        self.recurringRules = recurringRules
        self.parsedMessages = parsedMessages
        self.currencySettings = currencySettings
        self.contentDigestSHA256 = contentDigestSHA256
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decode(Int.self, forKey: .schemaVersion)
        exportedAt = try container.decode(Date.self, forKey: .exportedAt)
        accounts = try container.decode([AccountSnapshot].self, forKey: .accounts)
        categories = try container.decode([CategorySnapshot].self, forKey: .categories)
        transactions = try container.decode([TransactionSnapshot].self, forKey: .transactions)
        tags = try container.decodeIfPresent([TagSnapshot].self, forKey: .tags) ?? []
        budgets = try container.decodeIfPresent([BudgetSnapshot].self, forKey: .budgets) ?? []
        goals = try container.decodeIfPresent([GoalSnapshot].self, forKey: .goals) ?? []
        recurringRules = try container.decodeIfPresent(
            [RecurringRuleSnapshot].self,
            forKey: .recurringRules
        ) ?? []
        parsedMessages = try container.decodeIfPresent(
            [ParsedMessageSnapshot].self,
            forKey: .parsedMessages
        ) ?? []
        currencySettings = try container.decodeIfPresent(
            CurrencySettings.self,
            forKey: .currencySettings
        )
        contentDigestSHA256 = try container.decodeIfPresent(
            String.self,
            forKey: .contentDigestSHA256
        )
    }

    /// Creates a schema v2 archive with a computed SHA-256 content digest.
    public static func makeV2(
        exportedAt: Date = Date(),
        accounts: [AccountSnapshot],
        categories: [CategorySnapshot],
        transactions: [TransactionSnapshot],
        tags: [TagSnapshot] = [],
        budgets: [BudgetSnapshot] = [],
        goals: [GoalSnapshot] = [],
        recurringRules: [RecurringRuleSnapshot] = [],
        parsedMessages: [ParsedMessageSnapshot] = [],
        currencySettings: CurrencySettings? = nil
    ) throws -> BackupArchive {
        let unsigned = BackupArchive(
            schemaVersion: currentSchemaVersion,
            exportedAt: exportedAt,
            accounts: accounts,
            categories: categories,
            transactions: transactions,
            tags: tags,
            budgets: budgets,
            goals: goals,
            recurringRules: recurringRules,
            parsedMessages: parsedMessages,
            currencySettings: currencySettings,
            contentDigestSHA256: nil
        )
        let digest = try TransactionExporter.computeContentDigest(for: unsigned)
        return BackupArchive(
            schemaVersion: currentSchemaVersion,
            exportedAt: exportedAt,
            accounts: accounts,
            categories: categories,
            transactions: transactions,
            tags: tags,
            budgets: budgets,
            goals: goals,
            recurringRules: recurringRules,
            parsedMessages: parsedMessages,
            currencySettings: currencySettings,
            contentDigestSHA256: digest
        )
    }
}

/// Summary comparing a backup archive against existing local records before restore.
public struct BackupRestorePreview: Sendable, Equatable {
    public let schemaVersion: Int
    public let newTransactions: Int
    public let duplicateTransactions: Int
    public let newAccounts: Int
    public let duplicateAccounts: Int
    public let totalCategories: Int
    public let totalBudgets: Int
    public let totalGoals: Int
    public let totalRecurringRules: Int

    public init(
        schemaVersion: Int,
        newTransactions: Int,
        duplicateTransactions: Int,
        newAccounts: Int,
        duplicateAccounts: Int,
        totalCategories: Int,
        totalBudgets: Int,
        totalGoals: Int,
        totalRecurringRules: Int
    ) {
        self.schemaVersion = schemaVersion
        self.newTransactions = newTransactions
        self.duplicateTransactions = duplicateTransactions
        self.newAccounts = newAccounts
        self.duplicateAccounts = duplicateAccounts
        self.totalCategories = totalCategories
        self.totalBudgets = totalBudgets
        self.totalGoals = totalGoals
        self.totalRecurringRules = totalRecurringRules
    }
}

/// Validation errors thrown when decoding or verifying a `BackupArchive`.
public enum BackupValidationError: Error, Equatable, Sendable {
    case unsupportedSchemaVersion(Int)
    case integrityCheckFailed
}

/// Exports transactions to CSV and JSON, and creates/verifies/previews `BackupArchive` payloads.
public struct TransactionExporter: Sendable {
    public init() {}

    /// Exports transactions as RFC 4180 CSV.
    public func exportCSV(transactions: [TransactionSnapshot]) -> String {
        var lines = ["id,kind,amount,currency,merchant,note,date"]
        let formatter = ISO8601DateFormatter()
        for tx in transactions {
            let escapedMerchant = escapeCSV(tx.merchant)
            let escapedNote = escapeCSV(tx.note)
            let dateStr = formatter.string(from: tx.occurredAt)
            let row = [
                tx.id.uuidString,
                tx.kind.rawValue,
                "\(tx.money.amount)",
                tx.money.currency.rawValue,
                escapedMerchant,
                escapedNote,
                dateStr
            ].joined(separator: ",")
            lines.append(row)
        }
        return lines.joined(separator: "\n")
    }

    /// Encodes a `BackupArchive` to JSON `Data`.
    public func encodeBackup(_ archive: BackupArchive) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(archive)
    }

    /// Decodes a `BackupArchive` from JSON `Data` and verifies schema/integrity if signed.
    public func decodeBackup(_ data: Data) throws -> BackupArchive {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let archive = try decoder.decode(BackupArchive.self, from: data)
        try validateBackup(archive)
        return archive
    }

    /// Validates supported schema version and optional SHA-256 content digest.
    public func validateBackup(_ archive: BackupArchive) throws {
        guard (1 ... BackupArchive.currentSchemaVersion).contains(archive.schemaVersion) else {
            throw BackupValidationError.unsupportedSchemaVersion(archive.schemaVersion)
        }
        if let expectedDigest = archive.contentDigestSHA256 {
            let unsigned = BackupArchive(
                schemaVersion: archive.schemaVersion,
                exportedAt: archive.exportedAt,
                accounts: archive.accounts,
                categories: archive.categories,
                transactions: archive.transactions,
                tags: archive.tags,
                budgets: archive.budgets,
                goals: archive.goals,
                recurringRules: archive.recurringRules,
                parsedMessages: archive.parsedMessages,
                currencySettings: archive.currencySettings,
                contentDigestSHA256: nil
            )
            let actual = try Self.computeContentDigest(for: unsigned)
            guard actual == expectedDigest else {
                throw BackupValidationError.integrityCheckFailed
            }
        }
    }

    /// Builds a non-destructive preview of what restoring `archive` would import vs skip.
    public func restorePreview(
        archive: BackupArchive,
        existingAccountIDs: Set<UUID>,
        existingTransactionIDs: Set<UUID>
    ) -> BackupRestorePreview {
        let duplicateAccounts = archive.accounts
            .filter { existingAccountIDs.contains($0.id) }
            .count
        let duplicateTransactions = archive.transactions
            .filter { existingTransactionIDs.contains($0.id) }
            .count
        return BackupRestorePreview(
            schemaVersion: archive.schemaVersion,
            newTransactions: archive.transactions.count - duplicateTransactions,
            duplicateTransactions: duplicateTransactions,
            newAccounts: archive.accounts.count - duplicateAccounts,
            duplicateAccounts: duplicateAccounts,
            totalCategories: archive.categories.count,
            totalBudgets: archive.budgets.count,
            totalGoals: archive.goals.count,
            totalRecurringRules: archive.recurringRules.count
        )
    }

    /// Computes a deterministic SHA-256 hex digest over the canonical sorted-keys JSON payload.
    public static func computeContentDigest(for archive: BackupArchive) throws -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        let payload = try encoder.encode(archive)
        let digest = SHA256.hash(data: payload)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func escapeCSV(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            let doubled = value.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(doubled)\""
        }
        return value
    }
}
