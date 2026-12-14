import Foundation

/// Protocol for managing category spending budgets.
public protocol BudgetRepositoryProtocol: Sendable {
    func fetchAll() async throws -> [BudgetSnapshot]
    func fetch(id: UUID) async throws -> BudgetSnapshot?
    func fetch(forCategoryID categoryID: UUID) async throws -> BudgetSnapshot?
    func save(_ budget: BudgetSnapshot) async throws
    func delete(id: UUID) async throws
}
