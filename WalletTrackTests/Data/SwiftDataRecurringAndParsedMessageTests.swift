import Foundation
import SwiftData
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("SwiftDataRecurringAndParsedMessage Tests")
struct SwiftDataRecurringAndParsedMessageTests {
    @Test
    func savesFiltersAndDeletesRecurringRules() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataRecurringRuleRepository(modelContainer: container)
        let accountID = UUID()

        let active = RecurringRuleSnapshot(
            title: "Rent",
            amount: Money(amount: 45000, currency: .lkr),
            kind: .expense,
            frequency: .monthly,
            nextDueDate: .now,
            accountID: accountID,
            isActive: true
        )
        let paused = RecurringRuleSnapshot(
            title: "Gym",
            amount: Money(amount: 5000, currency: .lkr),
            kind: .expense,
            frequency: .monthly,
            nextDueDate: .now,
            accountID: accountID,
            isActive: false
        )

        try await repo.save(active)
        try await repo.save(paused)

        let activeOnly = try await repo.fetchAll(activeOnly: true)
        #expect(activeOnly.map(\.title) == ["Rent"])

        try await repo.delete(id: active.id)
        let all = try await repo.fetchAll(activeOnly: false)
        #expect(all.map(\.title) == ["Gym"])
    }

    @Test
    func savesFiltersAndDeletesParsedMessages() async throws {
        let container = try ModelContainerFactory.makeContainer(inMemory: true)
        let repo = SwiftDataParsedMessageRepository(modelContainer: container)

        let pending = ParsedMessageSnapshot(
            senderID: "COMB",
            confidence: 0.72,
            status: .pendingReview,
            extractedAmount: Money(amount: 2500, currency: .lkr)
        )
        let confirmed = ParsedMessageSnapshot(
            senderID: "HNB",
            confidence: 0.96,
            status: .confirmed
        )

        try await repo.save(pending)
        try await repo.save(confirmed)

        let review = try await repo.fetchAll(status: .pendingReview)
        #expect(review.map(\.senderID) == ["COMB"])

        try await repo.delete(id: pending.id)
        let fetched = try await repo.fetch(id: pending.id)
        #expect(fetched == nil)
    }
}
