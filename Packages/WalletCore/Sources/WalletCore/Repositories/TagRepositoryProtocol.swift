import Foundation

/// Protocol for managing user-defined transaction tags.
public protocol TagRepositoryProtocol: Sendable {
    func fetchAll() async throws -> [TagSnapshot]
    func fetch(id: UUID) async throws -> TagSnapshot?
    func save(_ tag: TagSnapshot) async throws
    func delete(id: UUID) async throws
}
