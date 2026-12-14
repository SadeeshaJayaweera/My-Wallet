import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `TransactionRepositoryProtocol`.
@ModelActor
public actor SwiftDataTransactionRepository: TransactionRepositoryProtocol {
    public func fetch(query: TransactionQuery) async throws -> [TransactionSnapshot] {
        let filtered = try filteredSnapshots(for: query)
        let start = min(query.offset, filtered.count)
        let sliced = filtered.dropFirst(start)
        if let limit = query.limit {
            return Array(sliced.prefix(max(0, limit)))
        }
        return Array(sliced)
    }

    public func fetch(id: UUID) async throws -> TransactionSnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func save(_ transaction: TransactionSnapshot) async throws {
        if let existing = try fetchModel(id: transaction.id) {
            existing.update(from: transaction)
        } else {
            let model = TransactionModel(
                id: transaction.id,
                kindRaw: transaction.kind.rawValue,
                amount: transaction.money.amount,
                currencyCode: transaction.money.currency.rawValue,
                accountID: transaction.accountID,
                destinationAccountID: transaction.destinationAccountID,
                categoryID: transaction.categoryID,
                tagIDs: transaction.tagIDs,
                merchant: transaction.merchant,
                note: transaction.note,
                occurredAt: transaction.occurredAt,
                referenceID: transaction.referenceID,
                needsReview: transaction.needsReview,
                createdAt: transaction.createdAt
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "Transaction", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    public func count(query: TransactionQuery) async throws -> Int {
        try filteredSnapshots(for: query).count
    }

    private func filteredSnapshots(for query: TransactionQuery) throws -> [TransactionSnapshot] {
        let descriptor = FetchDescriptor<TransactionModel>(
            sortBy: [SortDescriptor(\.occurredAt, order: .reverse)]
        )
        let normalizedSearch = query.searchText?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        return try modelContext.fetch(descriptor)
            .map { $0.toSnapshot() }
            .filter { tx in
                if let kind = query.kind, tx.kind != kind { return false }
                if let accountID = query.accountID {
                    let matchesAccount =
                        tx.accountID == accountID || tx.destinationAccountID == accountID
                    if !matchesAccount { return false }
                }
                if let categoryID = query.categoryID, tx.categoryID != categoryID { return false }
                if let tagID = query.tagID, !tx.tagIDs.contains(tagID) { return false }
                if let dateRange = query.dateRange, !dateRange.contains(tx.occurredAt) {
                    return false
                }
                if query.needsReviewOnly, !tx.needsReview { return false }
                if let search = normalizedSearch, !search.isEmpty {
                    let matchesMerchant = tx.merchant.lowercased().contains(search)
                    let matchesNote = tx.note.lowercased().contains(search)
                    if !matchesMerchant, !matchesNote { return false }
                }
                return true
            }
    }

    private func fetchModel(id: UUID) throws -> TransactionModel? {
        let descriptor = FetchDescriptor<TransactionModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
