import SwiftUI
import UniformTypeIdentifiers
import WalletCore

/// Export & Backup management page executing real CSV export, SHA-256 verified JSON backups,
/// AES-256-GCM encryption, and duplicate-safe restore with preview confirmation.
public struct ExportAndBackupView: View {
    @Environment(AppDependencies.self) private var dependencies

    @State private var passphrase = ""
    @State private var restorePassphrase = ""
    @State private var encryptBackup = true
    @State private var isWorking = false
    @State private var showFileImporter = false
    @State private var exportedFileURL: URL?
    @State private var pendingArchive: BackupArchive?
    @State private var pendingPreview: BackupRestorePreview?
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

            Section("Restore Backup") {
                SecureField("Passphrase (if encrypted)", text: $restorePassphrase)
                    .textContentType(.password)
                Button("Choose Backup File to Preview") {
                    showFileImporter = true
                }
                .disabled(isWorking)

                if let preview = pendingPreview {
                    VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                        Text("Backup Schema v\(preview.schemaVersion)")
                            .font(TypographyTokens.headline)
                        Text(
                            "New accounts: \(preview.newAccounts) "
                                + "(skip \(preview.duplicateAccounts) duplicates)"
                        )
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                        Text(
                            "New transactions: \(preview.newTransactions) "
                                + "(skip \(preview.duplicateTransactions) duplicates)"
                        )
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                    }
                    Button("Confirm Restore") {
                        Task { await confirmRestore() }
                    }
                    .disabled(isWorking)
                }
            }

            if isWorking {
                Section {
                    HStack(spacing: SpacingTokens.sm) {
                        ProgressView()
                        Text("Working...")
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
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.data, .json],
            allowsMultipleSelection: false
        ) { result in
            Task { await handleSelectedBackup(result) }
        }
    }

    private func makeRestoreService() -> BackupRestoreService {
        BackupRestoreService(
            accountRepository: dependencies.accountRepository,
            categoryRepository: dependencies.categoryRepository,
            tagRepository: dependencies.tagRepository,
            transactionRepository: dependencies.transactionRepository,
            budgetRepository: dependencies.budgetRepository,
            goalRepository: dependencies.goalRepository,
            recurringRuleRepository: dependencies.recurringRuleRepository,
            parsedMessageRepository: dependencies.parsedMessageRepository,
            currencySettingsStore: dependencies.currencySettingsStore,
            exporter: exporter,
            encryptor: encryptor
        )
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
            let archive = try await buildArchive()
            let rawData = try exporter.encodeBackup(archive)
            let payload = encryptBackup
                ? try encryptor.encrypt(rawData, passphrase: passphrase)
                : rawData
            let ext = encryptBackup ? "wtbackup.enc" : "wtbackup.json"
            let url = try writeTempFile(
                data: payload,
                filename: "WalletTrack-Backup-\(timestampString()).\(ext)"
            )
            exportedFileURL = url
            statusMessage = encryptBackup
                ? "Encrypted backup created (\(archive.transactions.count) transactions)."
                : "Signed backup created (\(archive.transactions.count) transactions)."
        } catch {
            errorMessage = "Backup failed: \(error.localizedDescription)"
        }
    }

    private func buildArchive() async throws -> BackupArchive {
        try await BackupArchive.makeV2(
            accounts: dependencies.accountRepository.fetchAll(includeArchived: true),
            categories: dependencies.categoryRepository.fetchAll(kind: nil),
            transactions: dependencies.transactionRepository.fetch(query: TransactionQuery()),
            tags: dependencies.tagRepository.fetchAll(),
            budgets: dependencies.budgetRepository.fetchAll(),
            goals: dependencies.goalRepository.fetchAll(),
            recurringRules: dependencies.recurringRuleRepository.fetchAll(activeOnly: false),
            parsedMessages: dependencies.parsedMessageRepository.fetchAll(status: nil),
            currencySettings: dependencies.currencySettingsStore.load()
        )
    }

    private func handleSelectedBackup(_ result: Result<[URL], Error>) async {
        isWorking = true
        statusMessage = nil
        errorMessage = nil
        pendingArchive = nil
        pendingPreview = nil
        defer { isWorking = false }

        do {
            let urls = try result.get()
            guard let url = urls.first else { return }
            let didAccess = url.startAccessingSecurityScopedResource()
            defer {
                if didAccess { url.stopAccessingSecurityScopedResource() }
            }
            let data = try Data(contentsOf: url)
            let service = makeRestoreService()
            let key = restorePassphrase.trimmingCharacters(in: .whitespacesAndNewlines)
            let archive = try service.decodeArchive(
                from: data,
                passphrase: key.isEmpty ? nil : key
            )
            pendingArchive = archive
            pendingPreview = try await service.preview(for: archive)
            statusMessage = "Backup verified and ready for preview."
        } catch {
            errorMessage = "Could not open backup: \(error.localizedDescription)"
        }
    }

    private func confirmRestore() async {
        guard let archive = pendingArchive else { return }
        isWorking = true
        statusMessage = nil
        errorMessage = nil
        defer { isWorking = false }

        do {
            let outcome = try await makeRestoreService().restore(archive: archive)
            pendingArchive = nil
            pendingPreview = nil
            statusMessage =
                "Restored \(outcome.importedAccounts) accounts and "
                    + "\(outcome.importedTransactions) transactions "
                    + "(skipped \(outcome.skippedDuplicates) duplicates)."
        } catch {
            errorMessage = "Restore failed and was rolled back: \(error.localizedDescription)"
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
