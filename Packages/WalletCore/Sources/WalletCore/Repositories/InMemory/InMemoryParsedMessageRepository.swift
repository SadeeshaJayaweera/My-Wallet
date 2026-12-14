import Foundation

/// Thread-safe in-memory parsed message repository for unit tests and previews.
public actor InMemoryParsedMessageRepository: ParsedMessageRepositoryProtocol {
    private var storage: [UUID: ParsedMessageSnapshot]

    /// Creates an in-memory parsed message repository with optional initial messages.
    public init(initialMessages: [ParsedMessageSnapshot] = []) {
        storage = Dictionary(uniqueKeysWithValues: initialMessages.map { ($0.id, $0) })
    }

    public func fetchAll(status: ParsedMessageStatus?) async throws -> [ParsedMessageSnapshot] {
        storage.values
            .filter { status == nil || $0.status == status }
            .sorted { $0.receivedAt > $1.receivedAt }
    }

    public func fetch(id: UUID) async throws -> ParsedMessageSnapshot? {
        storage[id]
    }

    public func save(_ message: ParsedMessageSnapshot) async throws {
        storage[message.id] = message
    }

    public func delete(id: UUID) async throws {
        guard storage.removeValue(forKey: id) != nil else {
            throw RepositoryError.notFound(entity: "ParsedMessage", id: id)
        }
    }
}
