import SwiftUI
import WalletCore

/// Export & Backup management page executing real CSV export, SHA-256 verified JSON backups,
/// and optional AES-256-GCM encryption written with complete file protection.
public struct ExportAndBackupView: View {
    @Environment(AppDependencies.self) private var dependencies

    @State private var passphrase = ""
    @State private var encryptBackup = true
    @State private var isWorking = false
    @State private var exportedFileURL: URL?
    @State private var statusMessage: String?
    @State private var errorMessage: String?

    private let exporter = TransactionExporter()
    private let encryptor = BackupEncryptor()

    public init() {}

    public var body: some View {
        Form {
            Section("Export Transactions") {
                Button("Export Transactions (CSV)") {
                    Task { await exportCSV() }
                }
                .disabled(isWorking)
            }

            Section("Offline Backup Archive (v2)") {
                Toggle("Encrypt with AES-256-GCM", isOn: $encryptBackup)
                if encryptBackup {
                    SecureField("Backup Passphrase", text: $passphrase)
                        .textContentType(.newPassword)
                }
                Button("Create Offline Backup") {
                    Task { await createBackup() }
                }
                .disabled(isWorking || (encryptBackup && passphrase.isEmpty))
            }

            if isWorking {
                Section {
                    HStack(spacing: SpacingTokens.sm) {
                        ProgressView()
                        Text("Preparing export...")
                            .foregroundStyle(ColorTokens.textSecondary)
                    }
                }
            }

            if let exportedFileURL {
                Section("Share Export") {
                    ShareLink(item: exportedFileURL) {
                        Label(
                            "Share \(exportedFileURL.lastPathComponent)",
                            systemImage: "square.and.arrow.up"
                        )
                    }
                }
            }

            if let statusMessage {
                Section("Status") {
                    Text(statusMessage)
                        .foregroundStyle(ColorTokens.income)
                }
            }

            if let errorMessage {
                Section("Error") {
                    Text(errorMessage)
                        .foregroundStyle(ColorTokens.expense)
                }
            }

            Section("Privacy & Integrity") {
                Label(
                    "Backups include a SHA-256 integrity digest and stay on-device until shared.",
                    systemImage: "lock.shield"
                )
                .foregroundStyle(ColorTokens.textSecondary)
            }
        }
        .navigationTitle("Export & Backup")
    }

    private func exportCSV() async {
        isWorking = true
        statusMessage = nil
        errorMessage = nil
        defer { isWorking = false }

        do {
            let transactions = try await dependencies.transactionRepository.fetch(
                query: TransactionQuery()
            )
            let csv = exporter.exportCSV(transactions: transactions)
            let url = try writeTempFile(
                data: Data(csv.utf8),
                filename: "WalletTrack-Transactions-\(timestampString()).csv"
            )
            exportedFileURL = url
            statusMessage = "Exported \(transactions.count) transactions to CSV."
        } catch {
            errorMessage = "CSV export failed: \(error.localizedDescription)"
        }
    }

    private func createBackup() async {
        isWorking = true
        statusMessage = nil
        errorMessage = nil
        defer { isWorking = false }

        do {
            let accounts = try await dependencies.accountRepository.fetchAll(includeArchived: true)
            let categories = try await dependencies.categoryRepository.fetchAll(kind: nil)
            let transactions = try await dependencies.transactionRepository.fetch(
                query: TransactionQuery()
            )
            let tags = try await dependencies.tagRepository.fetchAll()
            let budgets = try await dependencies.budgetRepository.fetchAll()
            let goals = try await dependencies.goalRepository.fetchAll()
            let recurring = try await dependencies.recurringRuleRepository
                .fetchAll(activeOnly: false)
            let parsedMessages = try await dependencies.parsedMessageRepository
                .fetchAll(status: nil)
            let currencySettings = dependencies.currencySettingsStore.load()

            let archive = try BackupArchive.makeV2(
                accounts: accounts,
                categories: categories,
                transactions: transactions,
                tags: tags,
                budgets: budgets,
                goals: goals,
                recurringRules: recurring,
                parsedMessages: parsedMessages,
                currencySettings: currencySettings
            )
            let rawData = try exporter.encodeBackup(archive)

            let payload: Data
            let ext: String
            if encryptBackup {
                payload = try encryptor.encrypt(rawData, passphrase: passphrase)
                ext = "wtbackup.enc"
            } else {
                payload = rawData
                ext = "wtbackup.json"
            }

            let url = try writeTempFile(
                data: payload,
                filename: "WalletTrack-Backup-\(timestampString()).\(ext)"
            )
            exportedFileURL = url
            statusMessage = encryptBackup
                ? "Encrypted backup created (\(transactions.count) transactions)."
                : "Signed backup created (\(transactions.count) transactions)."
        } catch {
            errorMessage = "Backup failed: \(error.localizedDescription)"
        }
    }

    private func writeTempFile(data: Data, filename: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try data.write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }

    private func timestampString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: Date())
    }
}
