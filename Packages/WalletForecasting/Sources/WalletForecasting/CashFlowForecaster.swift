import Foundation

/// Input parameters for cash-flow projection.
public struct CashFlowForecastInput: Sendable, Equatable {
    public let currentBalance: Decimal
    public let averageDailyIncome: Decimal
    public let averageDailyExpense: Decimal
    public let scheduledRecurringBills: Decimal
    public let horizonDays: Int

    public init(
        currentBalance: Decimal,
        averageDailyIncome: Decimal,
        averageDailyExpense: Decimal,
        scheduledRecurringBills: Decimal = 0,
        horizonDays: Int
    ) {
        self.currentBalance = currentBalance
        self.averageDailyIncome = averageDailyIncome
        self.averageDailyExpense = averageDailyExpense
        self.scheduledRecurringBills = scheduledRecurringBills
        self.horizonDays = max(1, horizonDays)
    }
}

/// Projected cash-flow summary with explicit assumptions and shortage warning.
public struct CashFlowForecastResult: Sendable, Equatable {
    public let horizonDays: Int
    public let projectedEndBalance: Decimal
    public let projectedNetChange: Decimal
    public let potentialShortage: Bool
    public let assumptions: String
    public let isEstimate: Bool
}

/// Deterministic 7/30/90-day cash-flow forecaster using `Decimal` arithmetic.
public struct CashFlowForecaster: Sendable {
    public init() {}

    /// Projects balance at the end of `input.horizonDays` with disclosed assumptions.
    public func forecast(_ input: CashFlowForecastInput) -> CashFlowForecastResult {
        let days = Decimal(input.horizonDays)
        let dailyNet = input.averageDailyIncome - input.averageDailyExpense
        let netChange = roundCurrency((dailyNet * days) - input.scheduledRecurringBills)
        let projectedEnd = roundCurrency(input.currentBalance + netChange)
        return CashFlowForecastResult(
            horizonDays: input.horizonDays,
            projectedEndBalance: projectedEnd,
            projectedNetChange: netChange,
            potentialShortage: projectedEnd < 0,
            assumptions: "Estimate based on historical daily averages minus scheduled bills. "
                + "Not guaranteed future income or expenditure.",
            isEstimate: true
        )
    }

    /// Evaluates Mean Absolute Error (MAE) between predicted and actual values.
    public func meanAbsoluteError(predicted: [Decimal], actual: [Decimal]) -> Decimal {
        let count = min(predicted.count, actual.count)
        guard count > 0 else { return 0 }
        var totalError = Decimal.zero
        for index in 0 ..< count {
            totalError += abs(predicted[index] - actual[index])
        }
        return roundCurrency(totalError / Decimal(count))
    }

    private func roundCurrency(_ value: Decimal) -> Decimal {
        var input = value
        var output = Decimal()
        NSDecimalRound(&output, &input, 2, .bankers)
        return output
    }
}
