import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `GoalRepositoryProtocol`.
@ModelActor
public actor SwiftDataGoalRepository: GoalRepositoryProtocol {
    public func fetchAll() async throws -> [GoalSnapshot] {
        let descriptor = FetchDescriptor<GoalModel>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor).map { $0.toSnapshot() }
    }

    public func fetch(id: UUID) async throws -> GoalSnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func save(_ goal: GoalSnapshot) async throws {
        if let existing = try fetchModel(id: goal.id) {
            existing.update(from: goal)
        } else {
            let model = GoalModel(
                id: goal.id,
                name: goal.name,
                targetAmount: goal.targetAmount.amount,
                savedAmount: goal.savedAmount.amount,
                currencyCode: goal.targetAmount.currency.rawValue,
                targetDate: goal.targetDate,
                iconName: goal.iconName,
                colorToken: goal.colorToken
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "Goal", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> GoalModel? {
        let descriptor = FetchDescriptor<GoalModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
