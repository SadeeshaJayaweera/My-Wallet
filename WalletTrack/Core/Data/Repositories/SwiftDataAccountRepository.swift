import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `AccountRepositoryProtocol`.
@ModelActor
public actor SwiftDataAccountRepository: AccountRepositoryProtocol {
    public func fetchAll(includeArchived: Bool) async throws -> [AccountSnapshot] {
        var descriptor = FetchDescriptor<AccountModel>(
            sortBy: [
                SortDescriptor(\.sortOrder),
                SortDescriptor(\.createdAt)
            ]
        )
        if !includeArchived {
            descriptor.predicate = #Predicate { !$0.isArchived }
        }
        return try modelContext.fetch(descriptor).map { $0.toSnapshot() }
    }

    public func fetch(id: UUID) async throws -> AccountSnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func save(_ account: AccountSnapshot) async throws {
        if let existing = try fetchModel(id: account.id) {
            existing.update(from: account)
        } else {
            let model = AccountModel(
                id: account.id,
                name: account.name,
                typeRaw: account.type.rawValue,
                currencyCode: account.currency.rawValue,
                openingBalance: account.openingBalance,
                iconName: account.iconName,
                colorToken: account.colorToken,
                sortOrder: account.sortOrder,
                isArchived: account.isArchived,
                createdAt: account.createdAt
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "Account", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    public func reorder(ids: [UUID]) async throws {
        for (index, id) in ids.enumerated() {
            guard let model = try fetchModel(id: id) else {
                throw RepositoryError.notFound(entity: "Account", id: id)
            }
            model.sortOrder = index
        }
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> AccountModel? {
        let descriptor = FetchDescriptor<AccountModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
