import Foundation
import Observation
import WalletCore

/// View model managing categories, subcategories, tags, and category merging.
@Observable
@MainActor
public final class CategoriesAndTagsViewModel {
    public private(set) var categories: [CategorySnapshot] = []
    public private(set) var tags: [TagSnapshot] = []
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?

    public var selectedKind: TransactionKind?

    private let categoryRepository: any CategoryRepositoryProtocol
    private let tagRepository: any TagRepositoryProtocol
    private let categoryMerger: CategoryMerger

    /// Creates a categories and tags view model.
    public init(
        categoryRepository: any CategoryRepositoryProtocol,
        tagRepository: any TagRepositoryProtocol,
        transactionRepository: any TransactionRepositoryProtocol
    ) {
        self.categoryRepository = categoryRepository
        self.tagRepository = tagRepository
        categoryMerger = CategoryMerger(
            categoryRepository: categoryRepository,
            transactionRepository: transactionRepository
        )
    }

    /// Loads categories and tags.
    public func load() async {
        isLoading = true
        errorMessage = nil
        do {
            categories = try await categoryRepository.fetchAll(kind: selectedKind)
            tags = try await tagRepository.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    /// Saves a category or subcategory.
    public func saveCategory(_ category: CategorySnapshot) async {
        do {
            try await categoryRepository.save(category)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Deletes a category and reassigns its transactions to `destinationID`.
    public func deleteCategory(id: UUID, reassignTo destinationID: UUID?) async {
        do {
            try await categoryMerger.deleteCategory(id: id, reassignTo: destinationID)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Saves a tag.
    public func saveTag(_ tag: TagSnapshot) async {
        do {
            try await tagRepository.save(tag)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Deletes a tag.
    public func deleteTag(id: UUID) async {
        do {
            try await tagRepository.delete(id: id)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
