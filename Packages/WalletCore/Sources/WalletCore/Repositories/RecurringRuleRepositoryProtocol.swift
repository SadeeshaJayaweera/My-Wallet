import Foundation

/// Protocol for managing recurring transaction rules.
public protocol RecurringRuleRepositoryProtocol: Sendable {
    func fetchAll(activeOnly: Bool) async throws -> [RecurringRuleSnapshot]
    func fetch(id: UUID) async throws -> RecurringRuleSnapshot?
    func save(_ rule: RecurringRuleSnapshot) async throws
    func delete(id: UUID) async throws
}
