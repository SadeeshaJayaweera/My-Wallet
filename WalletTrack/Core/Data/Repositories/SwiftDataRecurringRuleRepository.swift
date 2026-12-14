import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `RecurringRuleRepositoryProtocol`.
@ModelActor
public actor SwiftDataRecurringRuleRepository: RecurringRuleRepositoryProtocol {
    public func fetchAll(activeOnly: Bool) async throws -> [RecurringRuleSnapshot] {
        var descriptor = FetchDescriptor<RecurringRuleModel>(
            sortBy: [SortDescriptor(\.nextDueDate)]
        )
        if activeOnly {
            descriptor.predicate = #Predicate { $0.isActive }
        }
        return try modelContext.fetch(descriptor).map { $0.toSnapshot() }
    }

    public func fetch(id: UUID) async throws -> RecurringRuleSnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func save(_ rule: RecurringRuleSnapshot) async throws {
        if let existing = try fetchModel(id: rule.id) {
            existing.update(from: rule)
        } else {
            let model = RecurringRuleModel(
                id: rule.id,
                title: rule.title,
                amount: rule.amount.amount,
                currencyCode: rule.amount.currency.rawValue,
                kindRaw: rule.kind.rawValue,
                frequencyRaw: rule.frequency.rawValue,
                nextDueDate: rule.nextDueDate,
                accountID: rule.accountID,
                categoryID: rule.categoryID,
                isActive: rule.isActive
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "RecurringRule", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> RecurringRuleModel? {
        let descriptor = FetchDescriptor<RecurringRuleModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
