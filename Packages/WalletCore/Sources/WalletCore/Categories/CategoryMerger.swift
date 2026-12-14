import Foundation

/// Merges or deletes a category while reassigning existing transactions.
public actor CategoryMerger {
    private let categoryRepository: any CategoryRepositoryProtocol
    private let transactionRepository: any TransactionRepositoryProtocol

    /// Creates a category merger.
    public init(
        categoryRepository: any CategoryRepositoryProtocol,
        transactionRepository: any TransactionRepositoryProtocol
    ) {
        self.categoryRepository = categoryRepository
        self.transactionRepository = transactionRepository
    }

    /// Reassigns all transactions from `sourceID` to `destinationID` (or `nil` if uncategorized),
    /// then deletes `sourceID`.
    public func deleteCategory(id sourceID: UUID, reassignTo destinationID: UUID?) async throws {
        if sourceID == destinationID {
            throw RepositoryError.invalidInput("Cannot reassign a category to itself.")
        }

        let affected = try await transactionRepository.fetch(
            query: TransactionQuery(categoryID: sourceID)
        )
        for var tx in affected {
            tx.categoryID = destinationID
            try await transactionRepository.save(tx)
        }

        try await categoryRepository.delete(id: sourceID)
    }
}
