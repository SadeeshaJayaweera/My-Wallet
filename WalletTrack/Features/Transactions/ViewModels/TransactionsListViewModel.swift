import Foundation
import Observation
import WalletCore

/// View model managing the paginated, searchable, day-grouped transaction list.
@Observable
@MainActor
public final class TransactionsListViewModel {
    public private(set) var transactions: [TransactionSnapshot] = []
    public private(set) var dayGroups: [TransactionDayGroup] = []
    public private(set) var isLoading = false
    public private(set) var hasMore = false
    public private(set) var errorMessage: String?
    public private(set) var undoCandidate: TransactionSnapshot?

    public var searchText = ""
    public var selectedKind: TransactionKind?
    public var selectedAccountID: UUID?
    public var selectedCategoryID: UUID?

    private let repository: any TransactionRepositoryProtocol
    private let pageSize: Int
    private var undoBuffer = TransactionUndoBuffer()

    /// Creates a transaction list view model.
    public init(
        repository: any TransactionRepositoryProtocol,
        pageSize: Int = 30
    ) {
        self.repository = repository
        self.pageSize = max(1, pageSize)
    }

    /// Reloads the first page of transactions matching the current filters.
    public func loadInitial() async {
        isLoading = true
        errorMessage = nil
        do {
            let query = currentQuery(offset: 0)
            let fetched = try await repository.fetch(query: query)
            let total = try await repository.count(query: currentQuery(offset: 0, limit: nil))
            transactions = fetched
            dayGroups = TransactionDayGroup.group(fetched)
            hasMore = fetched.count < total
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    /// Loads the next page of transactions and appends them.
    public func loadMore() async {
        guard !isLoading, hasMore else { return }
        isLoading = true
        do {
            let query = currentQuery(offset: transactions.count)
            let fetched = try await repository.fetch(query: query)
            let total = try await repository.count(query: currentQuery(offset: 0, limit: nil))
            transactions.append(contentsOf: fetched)
            dayGroups = TransactionDayGroup.group(transactions)
            hasMore = transactions.count < total
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    /// Deletes a transaction and stores it in the undo buffer.
    public func delete(_ transaction: TransactionSnapshot) async {
        do {
            try await repository.delete(id: transaction.id)
            undoBuffer.recordDeletion(transaction)
            undoCandidate = transaction
            transactions.removeAll { $0.id == transaction.id }
            dayGroups = TransactionDayGroup.group(transactions)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Restores the most recently deleted transaction.
    public func undoDelete() async {
        guard let restored = undoBuffer.popUndo() else { return }
        undoCandidate = nil
        do {
            try await repository.save(restored)
            if !transactions.contains(where: { $0.id == restored.id }) {
                transactions.append(restored)
                transactions.sort { $0.occurredAt > $1.occurredAt }
            }
            dayGroups = TransactionDayGroup.group(transactions)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Clears all active search and filter selections.
    public func clearFilters() {
        searchText = ""
        selectedKind = nil
        selectedAccountID = nil
        selectedCategoryID = nil
    }

    private func currentQuery(offset: Int, limit: Int? = nil) -> TransactionQuery {
        TransactionQuery(
            searchText: searchText.isEmpty ? nil : searchText,
            kind: selectedKind,
            accountID: selectedAccountID,
            categoryID: selectedCategoryID,
            limit: limit ?? pageSize,
            offset: offset
        )
    }
}
