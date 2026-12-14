import Foundation

/// Thread-safe in-memory transaction repository for unit tests and previews.
public actor InMemoryTransactionRepository: TransactionRepositoryProtocol {
    private var storage: [UUID: TransactionSnapshot]

    /// Creates an in-memory transaction repository with optional initial entries.
    public init(initialTransactions: [TransactionSnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialTransactions.map { ($0.id, $0) })
    }

    public func fetch(query: TransactionQuery) async throws -> [TransactionSnapshot] {
        let filtered = filteredTransactions(for: query)
        let start = min(query.offset, filtered.count)
        let sliced = filtered.dropFirst(start)
        if let limit = query.limit {
            return Array(sliced.prefix(max(0, limit)))
        }
        return Array(sliced)
    }

    public func fetch(id: UUID) async throws -> TransactionSnapshot? {
        storage[id]
    }

    public func save(_ transaction: TransactionSnapshot) async throws {
        storage[transaction.id] = transaction
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "Transaction", id: id)
        }
    }

    public func count(query: TransactionQuery) async throws -> Int {
        filteredTransactions(for: query).count
    }

    private func filteredTransactions(for query: TransactionQuery) -> [TransactionSnapshot] {
        let normalizedSearch = query.searchText?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        return storage.values
            .filter { tx in
                if let kind = query.kind, tx.kind != kind { return false }
                if let accountID = query.accountID {
                    let matchesAccount = tx.accountID == accountID || tx
                        .destinationAccountID == accountID
                    if !matchesAccount { return false }
                }
                if let categoryID = query.categoryID, tx.categoryID != categoryID { return false }
                if let tagID = query.tagID, !tx.tagIDs.contains(tagID) { return false }
                if let dateRange = query.dateRange,
                   !dateRange.contains(tx.occurredAt) { return false }
                if query.needsReviewOnly, !tx.needsReview { return false }
                if let search = normalizedSearch, !search.isEmpty {
                    let matchesMerchant = tx.merchant.lowercased().contains(search)
                    let matchesNote = tx.note.lowercased().contains(search)
                    if !matchesMerchant, !matchesNote { return false }
                }
                return true
            }
            .sorted { $0.occurredAt > $1.occurredAt }
    }
}
