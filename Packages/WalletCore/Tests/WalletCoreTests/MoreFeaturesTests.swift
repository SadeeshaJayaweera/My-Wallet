import Testing
@testable import WalletCore

@Suite("CurrencyConverter, GoalProjection, and UpcomingBills Tests")
struct MoreFeaturesTests {
    @Test("CurrencyConverter converts between USD and LKR")
    func currencyConversion() throws {
        let usd = try CurrencyCode("USD")
        let lkr = try CurrencyCode("LKR")
        let converter = CurrencyConverter(ratesFromUSD: ["USD": 1, "LKR": 300])
        let converted = converter.convert(Money(amount: 10, currency: usd), to: lkr)
        #expect(converted?.amount == 3000)
        #expect(converted?.currency == lkr)
    }

    @Test("GoalProjectionCalculator estimates months remaining")
    func goalProjection() throws {
        let lkr = try CurrencyCode("LKR")
        let goal = GoalSnapshot(
            name: "Emergency",
            targetAmount: Money(amount: 100_000, currency: lkr),
            savedAmount: Money(amount: 25000, currency: lkr)
        )
        let calculator = GoalProjectionCalculator()
        #expect(calculator.monthsRemaining(for: goal, monthlyContribution: 25000) == 3)
    }

    @Test("UpcomingBillsCalculator filters active expense rules within window")
    func upcomingBills() throws {
        let lkr = try CurrencyCode("LKR")
        let accountID = AccountSnapshot(name: "Bank", type: .bank, currency: lkr, openingBalance: 0)
            .id
        let now = AccountSnapshot(name: "Ref", type: .cash, currency: lkr, openingBalance: 0)
            .createdAt

        let soon = RecurringRuleSnapshot(
            title: "Fiber",
            amount: Money(amount: 3500, currency: lkr),
            kind: .expense,
            frequency: .monthly,
            nextDueDate: now.addingTimeInterval(3 * 86400),
            accountID: accountID,
            isActive: true
        )
        let later = RecurringRuleSnapshot(
            title: "Insurance",
            amount: Money(amount: 12000, currency: lkr),
            kind: .expense,
            frequency: .yearly,
            nextDueDate: now.addingTimeInterval(60 * 86400),
            accountID: accountID,
            isActive: true
        )

        let calculator = UpcomingBillsCalculator()
        let upcoming = calculator.upcomingBills(
            from: [soon, later],
            startingAt: now,
            withinDays: 30
        )
        #expect(upcoming.count == 1)
        #expect(upcoming.first?.title == "Fiber")
    }
}
