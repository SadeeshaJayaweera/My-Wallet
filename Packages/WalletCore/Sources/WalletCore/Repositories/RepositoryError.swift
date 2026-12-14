import Foundation

/// Errors thrown by WalletTrack data repositories.
public enum RepositoryError: Error, Equatable, LocalizedError, Sendable {
    case notFound(entity: String, id: UUID)
    case duplicate(entity: String, reason: String)
    case invalidInput(String)
    case persistenceFailure(String)

    public var errorDescription: String? {
        switch self {
        case let .notFound(entity, id):
            "\(entity) with id \(id.uuidString) was not found."
        case let .duplicate(entity, reason):
            "Duplicate \(entity): \(reason)"
        case let .invalidInput(message):
            "Invalid repository input: \(message)"
        case let .persistenceFailure(message):
            "Persistence failure: \(message)"
        }
    }
}
