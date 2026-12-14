import Foundation

/// Thread-safe in-memory recurring rule repository for unit tests and previews.
public actor InMemoryRecurringRuleRepository: RecurringRuleRepositoryProtocol {
    private var storage: [UUID: RecurringRuleSnapshot]

    /// Creates an in-memory recurring rule repository with optional initial rules.
    public init(initialRules: [RecurringRuleSnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialRules.map { ($0.id, $0) })
    }

    public func fetchAll(activeOnly: Bool) async throws -> [RecurringRuleSnapshot] {
        storage.values
            .filter { !activeOnly || $0.isActive }
            .sorted { $0.nextDueDate < $1.nextDueDate }
    }

    public func fetch(id: UUID) async throws -> RecurringRuleSnapshot? {
        storage[id]
    }

    public func save(_ rule: RecurringRuleSnapshot) async throws {
        storage[rule.id] = rule
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "RecurringRule", id: id)
        }
    }
}
