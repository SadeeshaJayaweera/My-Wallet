import Foundation

/// Protocol for persisting local receipt photo attachments per transaction.
public protocol ReceiptAttachmentStoreProtocol: Sendable {
    func saveReceipt(data: Data, for transactionID: UUID) throws -> URL
    func loadReceipt(for transactionID: UUID) -> Data?
    func deleteReceipt(for transactionID: UUID) throws
}

/// File-system-backed receipt attachment store under Application Support.
public final class FileReceiptAttachmentStore: ReceiptAttachmentStoreProtocol, @unchecked Sendable {
    private let directoryURL: URL
    private let fileManager = FileManager.default

    /// Creates a file-backed receipt store.
    public init(directoryURL: URL? = nil) {
        if let directoryURL {
            self.directoryURL = directoryURL
        } else {
            let base = fileManager
                .urls(for: .applicationSupportDirectory, in: .userDomainMask)
                .first ?? URL(fileURLWithPath: NSTemporaryDirectory())
            self.directoryURL = base.appendingPathComponent("Receipts", isDirectory: true)
        }
    }

    public func saveReceipt(data: Data, for transactionID: UUID) throws -> URL {
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let url = fileURL(for: transactionID)
        try data.write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }

    public func loadReceipt(for transactionID: UUID) -> Data? {
        try? Data(contentsOf: fileURL(for: transactionID))
    }

    public func deleteReceipt(for transactionID: UUID) throws {
        let url = fileURL(for: transactionID)
        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }

    private func fileURL(for transactionID: UUID) -> URL {
        directoryURL.appendingPathComponent("\(transactionID.uuidString).jpg")
    }
}
