import Foundation

/// Thread-safe in-memory tag repository for unit tests and previews.
public actor InMemoryTagRepository: TagRepositoryProtocol {
    private var storage: [UUID: TagSnapshot]

    /// Creates an in-memory tag repository with optional initial tags.
    public init(initialTags: [TagSnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialTags.map { ($0.id, $0) })
    }

    public func fetchAll() async throws -> [TagSnapshot] {
        storage.values.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    public func fetch(id: UUID) async throws -> TagSnapshot? {
        storage[id]
    }

    public func save(_ tag: TagSnapshot) async throws {
        storage[tag.id] = tag
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "Tag", id: id)
        }
    }
}
