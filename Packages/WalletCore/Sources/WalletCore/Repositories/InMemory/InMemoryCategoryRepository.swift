import Foundation

/// Thread-safe in-memory category repository for unit tests and previews.
public actor InMemoryCategoryRepository: CategoryRepositoryProtocol {
    private var storage: [UUID: CategorySnapshot]

    /// Creates an in-memory category repository with optional initial categories.
    public init(initialCategories: [CategorySnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialCategories.map { ($0.id, $0) })
    }

    public func fetchAll(kind: TransactionKind?) async throws -> [CategorySnapshot] {
        storage.values
            .filter { kind == nil || $0.kind == kind }
            .sorted {
                if $0.sortOrder != $1.sortOrder {
                    return $0.sortOrder < $1.sortOrder
                }
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
    }

    public func fetch(id: UUID) async throws -> CategorySnapshot? {
        storage[id]
    }

    public func save(_ category: CategorySnapshot) async throws {
        storage[category.id] = category
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "Category", id: id)
        }
    }
}
