import Foundation

/// Computes upcoming recurring bills within a lookahead window.
public struct UpcomingBillsCalculator: Sendable {
    public init() {}

    /// Returns active expense rules due between `startDate` and `startDate + days`.
    public func upcomingBills(
        from rules: [RecurringRuleSnapshot],
        startingAt startDate: Date,
        withinDays days: Int = 30
    ) -> [RecurringRuleSnapshot] {
        let endDate = startDate.addingTimeInterval(TimeInterval(max(0, days)) * 86400)
        return rules
            .filter {
                $0.isActive && $0.kind == .expense && $0.nextDueDate >= startDate && $0
                    .nextDueDate <= endDate
            }
            .sorted { $0.nextDueDate < $1.nextDueDate }
    }
}
