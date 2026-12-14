import Foundation

/// Projects savings goal completion based on monthly contribution rate.
public struct GoalProjectionCalculator: Sendable {
    public init() {}

    /// Returns estimated months remaining to reach `goal.targetAmount`, or `nil` if contribution <=
    /// 0.
    public func monthsRemaining(
        for goal: GoalSnapshot,
        monthlyContribution: Decimal
    ) -> Int? {
        let remaining = goal.targetAmount.amount - goal.savedAmount.amount
        guard remaining > 0 else { return 0 }
        guard monthlyContribution > 0 else { return nil }
        let months = NSDecimalNumber(decimal: remaining / monthlyContribution).doubleValue
        return Int(ceil(months))
    }
}
