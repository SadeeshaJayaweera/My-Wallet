import Foundation

/// Full offline backup archive of WalletTrack domain snapshots.
public struct BackupArchive: Codable, Sendable, Equatable {
    public let schemaVersion: Int
    public let exportedAt: Date
    public let accounts: [AccountSnapshot]
    public let categories: [CategorySnapshot]
    public let transactions: [TransactionSnapshot]

    public init(
        schemaVersion: Int = 1,
        exportedAt: Date = Date(),
        accounts: [AccountSnapshot],
        categories: [CategorySnapshot],
        transactions: [TransactionSnapshot]
    ) {
        self.schemaVersion = schemaVersion
        self.exportedAt = exportedAt
        self.accounts = accounts
        self.categories = categories
        self.transactions = transactions
    }
}

/// Exports transactions to CSV and JSON, and creates/restores `BackupArchive` payloads.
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
        return try encoder.encode(archive)
    }

    /// Decodes a `BackupArchive` from JSON `Data`.
    public func decodeBackup(_ data: Data) throws -> BackupArchive {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(BackupArchive.self, from: data)
    }

    private func escapeCSV(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            let doubled = value.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(doubled)\""
        }
        return value
    }
}
