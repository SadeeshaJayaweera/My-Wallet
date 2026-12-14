import Foundation

/// Thread-safe in-memory savings goal repository for unit tests and previews.
public actor InMemoryGoalRepository: GoalRepositoryProtocol {
    private var storage: [UUID: GoalSnapshot]

    /// Creates an in-memory goal repository with optional initial goals.
    public init(initialGoals: [GoalSnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialGoals.map { ($0.id, $0) })
    }

    public func fetchAll() async throws -> [GoalSnapshot] {
        storage.values.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    public func fetch(id: UUID) async throws -> GoalSnapshot? {
        storage[id]
    }

    public func save(_ goal: GoalSnapshot) async throws {
        storage[goal.id] = goal
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "Goal", id: id)
        }
    }
}
