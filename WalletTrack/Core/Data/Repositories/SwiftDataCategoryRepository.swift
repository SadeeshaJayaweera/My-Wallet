import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `CategoryRepositoryProtocol`.
@ModelActor
public actor SwiftDataCategoryRepository: CategoryRepositoryProtocol {
    public func fetchAll(kind: TransactionKind?) async throws -> [CategorySnapshot] {
        let descriptor = FetchDescriptor<CategoryModel>(
            sortBy: [
                SortDescriptor(\.sortOrder),
                SortDescriptor(\.name)
            ]
        )
        return try modelContext.fetch(descriptor)
            .map { $0.toSnapshot() }
            .filter { kind == nil || $0.kind == kind }
    }

    public func fetch(id: UUID) async throws -> CategorySnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func save(_ category: CategorySnapshot) async throws {
        if let existing = try fetchModel(id: category.id) {
            existing.update(from: category)
        } else {
            let model = CategoryModel(
                id: category.id,
                name: category.name,
                iconName: category.iconName,
                colorToken: category.colorToken,
                kindRaw: category.kind.rawValue,
                parentCategoryID: category.parentCategoryID,
                sortOrder: category.sortOrder
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "Category", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> CategoryModel? {
        let descriptor = FetchDescriptor<CategoryModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
