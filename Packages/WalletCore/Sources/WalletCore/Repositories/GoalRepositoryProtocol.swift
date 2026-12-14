import Foundation

/// Protocol for managing savings goals.
public protocol GoalRepositoryProtocol: Sendable {
    func fetchAll() async throws -> [GoalSnapshot]
    func fetch(id: UUID) async throws -> GoalSnapshot?
    func save(_ goal: GoalSnapshot) async throws
    func delete(id: UUID) async throws
}
