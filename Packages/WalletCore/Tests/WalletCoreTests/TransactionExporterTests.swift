import Testing
@testable import WalletCore

@Suite("TransactionExporter Tests")
struct TransactionExporterTests {
    @Test("Exports transactions to CSV with proper escaping")
    func csvExport() throws {
        let lkr = try CurrencyCode("LKR")
        let accountID = AccountSnapshot(name: "Cash", type: .cash, currency: lkr, openingBalance: 0)
            .id
        let tx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 1250, currency: lkr),
            accountID: accountID,
            merchant: "Cafe, Inc",
            note: "Lunch"
        )

        let exporter = TransactionExporter()
        let csv = exporter.exportCSV(transactions: [tx])
        #expect(csv.contains("id,kind,amount,currency,merchant,note,date"))
        #expect(csv.contains("\"Cafe, Inc\""))
        #expect(csv.contains("1250,LKR"))
    }

    @Test("Round-trips BackupArchive through JSON")
    func backupRoundTrip() throws {
        let lkr = try CurrencyCode("LKR")
        let account = AccountSnapshot(
            name: "Cash",
            type: .cash,
            currency: lkr,
            openingBalance: 1000
        )
        let archive = BackupArchive(
            accounts: [account],
            categories: [],
            transactions: []
        )

        let exporter = TransactionExporter()
        let data = try exporter.encodeBackup(archive)
        let decoded = try exporter.decodeBackup(data)
        #expect(decoded.schemaVersion == 1)
        #expect(decoded.accounts.first?.name == "Cash")
    }
}
