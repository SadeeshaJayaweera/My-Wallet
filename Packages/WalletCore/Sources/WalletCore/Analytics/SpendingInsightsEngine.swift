import Foundation

/// Summary of spending velocity and month-over-month change.
public struct SpendingInsights: Sendable, Equatable {
    public let dailyBurnRate: Decimal
    public let projectedMonthTotal: Decimal
    public let monthOverMonthDeltaPercent: Double?

    public init(
        dailyBurnRate: Decimal,
        projectedMonthTotal: Decimal,
        monthOverMonthDeltaPercent: Double?
    ) {
        self.dailyBurnRate = dailyBurnRate
        self.projectedMonthTotal = projectedMonthTotal
        self.monthOverMonthDeltaPercent = monthOverMonthDeltaPercent
    }
}

/// Computes daily burn rate, projected month-end spend, and month-over-month deltas.
public struct SpendingInsightsEngine: Sendable {
    public init() {}

    /// Computes spending insights from current and previous period expenses.
    public func compute(
        currentPeriodExpense: Decimal,
        previousPeriodExpense: Decimal,
        daysElapsed: Int,
        totalDaysInPeriod: Int = 30
    ) -> SpendingInsights {
        let safeDays = max(1, daysElapsed)
        let burnRate = currentPeriodExpense / Decimal(safeDays)
        let projected = burnRate * Decimal(max(1, totalDaysInPeriod))

        let deltaPercent: Double?
        if previousPeriodExpense > 0 {
            let diff = currentPeriodExpense - previousPeriodExpense
            let ratio = NSDecimalNumber(decimal: (diff / previousPeriodExpense) * 100).doubleValue
            deltaPercent = ratio
        } else {
            deltaPercent = nil
        }

        return SpendingInsights(
            dailyBurnRate: burnRate,
            projectedMonthTotal: projected,
            monthOverMonthDeltaPercent: deltaPercent
        )
    }
}
