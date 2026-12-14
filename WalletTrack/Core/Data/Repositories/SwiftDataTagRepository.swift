import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `TagRepositoryProtocol`.
@ModelActor
public actor SwiftDataTagRepository: TagRepositoryProtocol {
    public func fetchAll() async throws -> [TagSnapshot] {
        let descriptor = FetchDescriptor<TagModel>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor).map { $0.toSnapshot() }
    }

    public func fetch(id: UUID) async throws -> TagSnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func save(_ tag: TagSnapshot) async throws {
        if let existing = try fetchModel(id: tag.id) {
            existing.update(from: tag)
        } else {
            let model = TagModel(
                id: tag.id,
                name: tag.name,
                colorToken: tag.colorToken
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "Tag", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> TagModel? {
        let descriptor = FetchDescriptor<TagModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
