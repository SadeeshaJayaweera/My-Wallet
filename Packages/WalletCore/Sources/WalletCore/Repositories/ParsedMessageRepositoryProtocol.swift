import Foundation

/// Protocol for managing parsed SMS and share-sheet message records.
public protocol ParsedMessageRepositoryProtocol: Sendable {
    func fetchAll(status: ParsedMessageStatus?) async throws -> [ParsedMessageSnapshot]
    func fetch(id: UUID) async throws -> ParsedMessageSnapshot?
    func save(_ message: ParsedMessageSnapshot) async throws
    func delete(id: UUID) async throws
}
