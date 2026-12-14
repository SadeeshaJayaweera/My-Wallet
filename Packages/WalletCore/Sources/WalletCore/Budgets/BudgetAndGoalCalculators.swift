import Foundation

/// Threshold alert level for a category budget.
public enum BudgetAlertLevel: String, Sendable, Equatable {
    case none
    case warning80
    case exceeded100
}

/// Computed progress for a single category budget.
public struct BudgetProgress: Sendable, Equatable {
    public let spent: Decimal
    public let effectiveLimit: Decimal
    public let remaining: Decimal
    public let fraction: Double
    public let alertLevel: BudgetAlertLevel

    public init(
        spent: Decimal,
        effectiveLimit: Decimal,
        remaining: Decimal,
        fraction: Double,
        alertLevel: BudgetAlertLevel
    ) {
        self.spent = spent
        self.effectiveLimit = effectiveLimit
        self.remaining = remaining
        self.fraction = fraction
        self.alertLevel = alertLevel
    }
}

/// Computes category budget usage, rollover, and 80%/100% alert thresholds.
public struct BudgetProgressCalculator: Sendable {
    public init() {}

    /// Evaluates budget progress for a category given expense transactions and optional rollover.
    public func progress(
        for budget: BudgetSnapshot,
        transactions: [TransactionSnapshot],
        rolloverAmount: Decimal = 0
    ) -> BudgetProgress {
        let effectiveLimit = max(
            0,
            budget.limit.amount + (budget.rolloverEnabled ? rolloverAmount : 0)
        )
        let spent = transactions
            .filter { $0.kind == .expense && $0.categoryID == budget.categoryID }
            .reduce(Decimal.zero) { $0 + $1.money.amount }

        let remaining = effectiveLimit - spent
        let fraction: Double = if effectiveLimit > 0 {
            NSDecimalNumber(decimal: spent / effectiveLimit).doubleValue
        } else {
            spent > 0 ? 1.0 : 0.0
        }

        let alertLevel: BudgetAlertLevel = if fraction >= 1.0 {
            .exceeded100
        } else if fraction >= 0.8 {
            .warning80
        } else {
            .none
        }

        return BudgetProgress(
            spent: spent,
            effectiveLimit: effectiveLimit,
            remaining: remaining,
            fraction: fraction,
            alertLevel: alertLevel
        )
    }
}

/// Computes savings goal completion fraction and remaining amount.
public struct GoalProgressCalculator: Sendable {
    public init() {}

    /// Returns completion fraction in `0.0...1.0` for a savings goal.
    public func completionFraction(for goal: GoalSnapshot) -> Double {
        guard goal.targetAmount.amount > 0 else { return 0 }
        let ratio = NSDecimalNumber(decimal: goal.savedAmount.amount / goal.targetAmount.amount)
            .doubleValue
        return min(1.0, max(0.0, ratio))
    }
}
