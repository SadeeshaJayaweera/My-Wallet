import Foundation

/// Asset categories tracked in WalletTrack Wealth.
public enum AssetCategory: String, CaseIterable, Codable, Sendable {
    case property
    case vehicle
    case fixedDeposit
    case stocks
    case unitTrust
    case gold
    case other
}

/// Historical manual valuation entry for an asset.
public struct AssetValuationRecord: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let value: Decimal
    public let recordedAt: Date
    public let note: String

    public init(id: UUID = UUID(), value: Decimal, recordedAt: Date = Date(), note: String = "") {
        self.id = id
        self.value = value
        self.recordedAt = recordedAt
        self.note = note
    }
}

/// Manually valued wealth asset (explicitly marked as non-live pricing).
public struct AssetSnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let name: String
    public let category: AssetCategory
    public let currency: CurrencyCode
    public let currentValue: Decimal
    public let isLiveMarketPrice: Bool
    public let history: [AssetValuationRecord]

    public init(
        id: UUID = UUID(),
        name: String,
        category: AssetCategory,
        currency: CurrencyCode = .lkr,
        currentValue: Decimal,
        isLiveMarketPrice: Bool = false,
        history: [AssetValuationRecord] = []
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.currency = currency
        self.currentValue = currentValue
        self.isLiveMarketPrice = isLiveMarketPrice
        self.history = history
    }
}

/// Financial Independence (FI) projection result with disclosed assumptions.
public struct FinancialIndependenceProjection: Sendable, Equatable {
    public let targetWealth: Decimal
    public let estimatedMonths: Int?
    public let realAnnualReturnPercent: Decimal
    public let withdrawalRatePercent: Decimal
    public let disclaimer: String
}

/// Computes FI targets, timelines, and what-if wealth scenarios.
public struct FinancialIndependenceCalculator: Sendable {
    public init() {}

    /// Estimates months to reach FI target using real (inflation-adjusted) return assumptions.
    public func project(
        annualExpenses: Decimal,
        currentNetWorth: Decimal,
        monthlyContribution: Decimal,
        expectedAnnualReturnPercent: Decimal = 8,
        expectedInflationPercent: Decimal = 5,
        withdrawalRatePercent: Decimal = 4
    ) -> FinancialIndependenceProjection {
        let disclaimer =
            "Hypothetical estimate assuming constant real return; not a guarantee."
        guard annualExpenses > 0, withdrawalRatePercent > 0 else {
            return FinancialIndependenceProjection(
                targetWealth: 0,
                estimatedMonths: nil,
                realAnnualReturnPercent: expectedAnnualReturnPercent - expectedInflationPercent,
                withdrawalRatePercent: withdrawalRatePercent,
                disclaimer: disclaimer
            )
        }

        let target = roundCurrency(annualExpenses / (withdrawalRatePercent / 100))
        let realReturn = expectedAnnualReturnPercent - expectedInflationPercent
        if currentNetWorth >= target {
            return FinancialIndependenceProjection(
                targetWealth: target,
                estimatedMonths: 0,
                realAnnualReturnPercent: realReturn,
                withdrawalRatePercent: withdrawalRatePercent,
                disclaimer: disclaimer
            )
        }

        let monthlyRate = (realReturn / 100) / 12
        var balance = currentNetWorth
        for month in 1 ... 1200 {
            balance = balance * (1 + monthlyRate) + monthlyContribution
            if balance >= target {
                return FinancialIndependenceProjection(
                    targetWealth: target,
                    estimatedMonths: month,
                    realAnnualReturnPercent: realReturn,
                    withdrawalRatePercent: withdrawalRatePercent,
                    disclaimer: disclaimer
                )
            }
        }
        return FinancialIndependenceProjection(
            targetWealth: target,
            estimatedMonths: nil,
            realAnnualReturnPercent: realReturn,
            withdrawalRatePercent: withdrawalRatePercent,
            disclaimer: disclaimer
        )
    }

    private func roundCurrency(_ value: Decimal) -> Decimal {
        var input = value
        var output = Decimal()
        NSDecimalRound(&output, &input, 2, .bankers)
        return output
    }
}

/// Output of a what-if financial scenario simulation.
public struct WhatIfResult: Sendable, Equatable {
    public let scenarioName: String
    public let monthlyCashflowImpact: Decimal
    public let projectedTwelveMonthNetWorthDelta: Decimal
    public let assumptions: String
}

/// Simulates large purchases, salary changes, spending reductions, and loan payments.
public struct WhatIfSimulator: Sendable {
    public init() {}

    /// Evaluates the 12-month cashflow and net-worth impact of a recurring or one-off change.
    public func simulate(
        scenarioName: String,
        oneTimeCashImpact: Decimal = 0,
        monthlyIncomeChange: Decimal = 0,
        monthlyExpenseChange: Decimal = 0
    ) -> WhatIfResult {
        let monthlyDelta = monthlyIncomeChange - monthlyExpenseChange
        let yearlyDelta = oneTimeCashImpact + (monthlyDelta * 12)
        return WhatIfResult(
            scenarioName: scenarioName,
            monthlyCashflowImpact: monthlyDelta,
            projectedTwelveMonthNetWorthDelta: yearlyDelta,
            assumptions: "Linear 12-month projection excluding investment returns and taxes."
        )
    }
}
