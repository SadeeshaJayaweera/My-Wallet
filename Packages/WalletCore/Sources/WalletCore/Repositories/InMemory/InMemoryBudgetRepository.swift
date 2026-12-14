import Foundation

/// Thread-safe in-memory budget repository for unit tests and previews.
public actor InMemoryBudgetRepository: BudgetRepositoryProtocol {
    private var storage: [UUID: BudgetSnapshot]

    /// Creates an in-memory budget repository with optional initial budgets.
    public init(initialBudgets: [BudgetSnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialBudgets.map { ($0.id, $0) })
    }

    public func fetchAll() async throws -> [BudgetSnapshot] {
        storage.values.sorted { $0.startDate < $1.startDate }
    }

    public func fetch(id: UUID) async throws -> BudgetSnapshot? {
        storage[id]
    }

    public func fetch(forCategoryID categoryID: UUID) async throws -> BudgetSnapshot? {
        storage.values.first { $0.categoryID == categoryID }
    }

    public func save(_ budget: BudgetSnapshot) async throws {
        storage[budget.id] = budget
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "Budget", id: id)
        }
    }
}
