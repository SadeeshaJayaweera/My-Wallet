import Testing
@testable import WalletCore

@Suite("BackupArchive v2 & Encryption Tests")
struct BackupV2Tests {
    @Test("Schema v2 includes all domain entities and passes SHA-256 verification")
    func v2RoundTripAndDigest() throws {
        let lkr = try CurrencyCode("LKR")
        let account = AccountSnapshot(name: "Savings", type: .bank, currency: lkr)
        let tag = TagSnapshot(name: "Travel")
        let archive = try BackupArchive.makeV2(
            accounts: [account],
            categories: [],
            transactions: [],
            tags: [tag]
        )
        #expect(archive.schemaVersion == 2)
        #expect(archive.contentDigestSHA256 != nil)

        let exporter = TransactionExporter()
        let encoded = try exporter.encodeBackup(archive)
        let decoded = try exporter.decodeBackup(encoded)
        #expect(decoded.tags.first?.name == "Travel")
        #expect(decoded.contentDigestSHA256 == archive.contentDigestSHA256)
    }

    @Test("Tampered content digest fails integrity validation")
    func tamperedDigestRejected() throws {
        let lkr = try CurrencyCode("LKR")
        let account = AccountSnapshot(name: "Savings", type: .bank, currency: lkr)
        let signed = try BackupArchive.makeV2(
            accounts: [account],
            categories: [],
            transactions: []
        )
        let tampered = BackupArchive(
            schemaVersion: signed.schemaVersion,
            exportedAt: signed.exportedAt,
            accounts: [AccountSnapshot(name: "Altered", type: .cash, currency: lkr)],
            categories: [],
            transactions: [],
            contentDigestSHA256: signed.contentDigestSHA256
        )

        let exporter = TransactionExporter()
        #expect(throws: BackupValidationError.integrityCheckFailed) {
            try exporter.validateBackup(tampered)
        }
    }

    @Test("Restore preview separates new records from duplicates")
    func restorePreviewDuplicates() throws {
        let lkr = try CurrencyCode("LKR")
        let existingAccount = AccountSnapshot(name: "Cash", type: .cash, currency: lkr)
        let newAccount = AccountSnapshot(name: "Bank", type: .bank, currency: lkr)
        let existingTx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 500, currency: lkr),
            accountID: existingAccount.id
        )
        let newTx = TransactionSnapshot(
            kind: .income,
            money: Money(amount: 2500, currency: lkr),
            accountID: newAccount.id
        )
        let archive = try BackupArchive.makeV2(
            accounts: [existingAccount, newAccount],
            categories: [],
            transactions: [existingTx, newTx]
        )

        let preview = TransactionExporter().restorePreview(
            archive: archive,
            existingAccountIDs: [existingAccount.id],
            existingTransactionIDs: [existingTx.id]
        )
        #expect(preview.newAccounts == 1)
        #expect(preview.duplicateAccounts == 1)
        #expect(preview.newTransactions == 1)
        #expect(preview.duplicateTransactions == 1)
    }

    @Test("AES-GCM backup encryption round-trips and rejects wrong passphrase")
    func encryptedBackupRoundTrip() throws {
        let lkr = try CurrencyCode("LKR")
        let archive = try BackupArchive.makeV2(
            accounts: [AccountSnapshot(name: "Savings", type: .bank, currency: lkr)],
            categories: [],
            transactions: []
        )
        let exporter = TransactionExporter()
        let payload = try exporter.encodeBackup(archive)

        let encryptor = BackupEncryptor()
        let encrypted = try encryptor.encrypt(payload, passphrase: "correct-horse-battery")
        #expect(encrypted != payload)

        let decrypted = try encryptor.decrypt(encrypted, passphrase: "correct-horse-battery")
        #expect(decrypted == payload)

        #expect(throws: BackupCryptoError.decryptionFailed) {
            _ = try encryptor.decrypt(encrypted, passphrase: "wrong-passphrase")
        }
    }
}
