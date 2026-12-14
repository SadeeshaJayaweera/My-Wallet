import Testing
@testable import WalletCore

@Suite("RecurringRuleEngine & SubscriptionDetector Tests")
struct RecurringRuleEngineTests {
    @Test("Filters due active rules and advances next occurrence")
    func dueRulesAndNextOccurrence() throws {
        let lkr = try CurrencyCode("LKR")
        let accountID = AccountSnapshot(name: "Bank", type: .bank, currency: lkr, openingBalance: 0)
            .id
        let now = AccountSnapshot(name: "Ref", type: .cash, currency: lkr, openingBalance: 0)
            .createdAt

        let dueRule = RecurringRuleSnapshot(
            title: "Rent",
            amount: Money(amount: 50000, currency: lkr),
            kind: .expense,
            frequency: .monthly,
            nextDueDate: now.addingTimeInterval(-60),
            accountID: accountID,
            isActive: true
        )
        let futureRule = RecurringRuleSnapshot(
            title: "Internet",
            amount: Money(amount: 2500, currency: lkr),
            kind: .expense,
            frequency: .monthly,
            nextDueDate: now.addingTimeInterval(86400),
            accountID: accountID,
            isActive: true
        )

        let engine = RecurringRuleEngine()
        let due = engine.dueRules(from: [dueRule, futureRule], asOf: now)
        #expect(due.count == 1)
        #expect(due.first?.title == "Rent")
        #expect(engine.nextOccurrence(after: now, frequency: .daily) > now)
    }

    @Test("Detects repeated merchant+amount pairs as subscription candidates")
    func subscriptionDetection() throws {
        let lkr = try CurrencyCode("LKR")
        let accountID = AccountSnapshot(name: "Card", type: .card, currency: lkr, openingBalance: 0)
            .id
        let txs = [
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 1500, currency: lkr),
                accountID: accountID,
                merchant: "Netflix"
            ),
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 1500, currency: lkr),
                accountID: accountID,
                merchant: "Netflix"
            ),
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 450, currency: lkr),
                accountID: accountID,
                merchant: "Cafe"
            )
        ]

        let detector = SubscriptionDetector()
        let candidates = detector.detect(in: txs)
        #expect(candidates.count == 1)
        #expect(candidates.first?.merchant == "Netflix")
        #expect(candidates.first?.occurrences == 2)
    }
}
