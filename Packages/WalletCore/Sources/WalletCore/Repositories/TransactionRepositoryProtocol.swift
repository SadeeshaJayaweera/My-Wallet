import Foundation

/// Protocol for querying and mutating transactions.
public protocol TransactionRepositoryProtocol: Sendable {
    func fetch(query: TransactionQuery) async throws -> [TransactionSnapshot]
    func fetch(id: UUID) async throws -> TransactionSnapshot?
    func save(_ transaction: TransactionSnapshot) async throws
    func delete(id: UUID) async throws
    func count(query: TransactionQuery) async throws -> Int
}
