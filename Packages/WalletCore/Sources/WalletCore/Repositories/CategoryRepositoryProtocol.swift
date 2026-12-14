import Foundation

/// Protocol for managing transaction categories.
public protocol CategoryRepositoryProtocol: Sendable {
    func fetchAll(kind: TransactionKind?) async throws -> [CategorySnapshot]
    func fetch(id: UUID) async throws -> CategorySnapshot?
    func save(_ category: CategorySnapshot) async throws
    func delete(id: UUID) async throws
}
