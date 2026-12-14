import Foundation

/// Protocol for managing wallet and bank accounts.
public protocol AccountRepositoryProtocol: Sendable {
    func fetchAll(includeArchived: Bool) async throws -> [AccountSnapshot]
    func fetch(id: UUID) async throws -> AccountSnapshot?
    func save(_ account: AccountSnapshot) async throws
    func delete(id: UUID) async throws
    func reorder(ids: [UUID]) async throws
}
