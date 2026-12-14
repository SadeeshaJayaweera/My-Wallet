import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `BudgetRepositoryProtocol`.
@ModelActor
public actor SwiftDataBudgetRepository: BudgetRepositoryProtocol {
    public func fetchAll() async throws -> [BudgetSnapshot] {
        let descriptor = FetchDescriptor<BudgetModel>(
            sortBy: [SortDescriptor(\.startDate)]
        )
        return try modelContext.fetch(descriptor).map { $0.toSnapshot() }
    }

    public func fetch(id: UUID) async throws -> BudgetSnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func fetch(forCategoryID categoryID: UUID) async throws -> BudgetSnapshot? {
        let descriptor = FetchDescriptor<BudgetModel>(
            predicate: #Predicate { $0.categoryID == categoryID }
        )
        return try modelContext.fetch(descriptor).first?.toSnapshot()
    }

    public func save(_ budget: BudgetSnapshot) async throws {
        if let existing = try fetchModel(id: budget.id) {
            existing.update(from: budget)
        } else {
            let model = BudgetModel(
                id: budget.id,
                categoryID: budget.categoryID,
                limitAmount: budget.limit.amount,
                currencyCode: budget.limit.currency.rawValue,
                periodRaw: budget.period.rawValue,
                rolloverEnabled: budget.rolloverEnabled,
                startDate: budget.startDate
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "Budget", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> BudgetModel? {
        let descriptor = FetchDescriptor<BudgetModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
