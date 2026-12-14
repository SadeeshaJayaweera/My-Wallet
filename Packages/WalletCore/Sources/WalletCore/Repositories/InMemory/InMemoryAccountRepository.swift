import Foundation

/// Thread-safe in-memory account repository for unit tests and previews.
public actor InMemoryAccountRepository: AccountRepositoryProtocol {
    private var storage: [UUID: AccountSnapshot]

    /// Creates an in-memory account repository with optional initial accounts.
    public init(initialAccounts: [AccountSnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialAccounts.map { ($0.id, $0) })
    }

    public func fetchAll(includeArchived: Bool) async throws -> [AccountSnapshot] {
        storage.values
            .filter { includeArchived || !$0.isArchived }
            .sorted {
                if $0.sortOrder != $1.sortOrder {
                    return $0.sortOrder < $1.sortOrder
                }
                return $0.createdAt < $1.createdAt
            }
    }

    public func fetch(id: UUID) async throws -> AccountSnapshot? {
        storage[id]
    }

    public func save(_ account: AccountSnapshot) async throws {
        storage[account.id] = account
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "Account", id: id)
        }
    }

    public func reorder(ids: [UUID]) async throws {
        for (index, id) in ids.enumerated() {
            guard var account = storage[id] else {
                throw RepositoryError.notFound(entity: "Account", id: id)
            }
            account.sortOrder = index
            storage[id] = account
        }
    }
}
