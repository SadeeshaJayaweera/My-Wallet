import Foundation

/// Inputs used to compute WalletTrack's explainable Financial Health Score.
///
/// Weights are documented **product assumptions** (not official financial standards):
/// - Savings behaviour: 25%
/// - Budget adherence: 20%
/// - Debt burden: 20%
/// - Emergency reserve: 20%
/// - Cash-flow stability: 15%
public struct FinancialHealthInput: Sendable, Equatable {
    public let savingsRatePercent: Decimal?
    public let budgetAdherencePercent: Decimal?
    public let debtToIncomePercent: Decimal?
    public let emergencyFundMonths: Decimal?
    public let positiveCashflowMonthsRatio: Decimal?

    public init(
        savingsRatePercent: Decimal? = nil,
        budgetAdherencePercent: Decimal? = nil,
        debtToIncomePercent: Decimal? = nil,
        emergencyFundMonths: Decimal? = nil,
        positiveCashflowMonthsRatio: Decimal? = nil
    ) {
        self.savingsRatePercent = savingsRatePercent
        self.budgetAdherencePercent = budgetAdherencePercent
        self.debtToIncomePercent = debtToIncomePercent
        self.emergencyFundMonths = emergencyFundMonths
        self.positiveCashflowMonthsRatio = positiveCashflowMonthsRatio
    }
}

/// Breakdown of a single scored dimension.
public struct FinancialHealthComponent: Sendable, Equatable {
    public let name: String
    public let weight: Decimal
    public let score: Int?
    public let summary: String
}

/// Complete explainable Financial Health Score output.
public struct FinancialHealthReport: Sendable, Equatable {
    public let overallScore: Int
    public let components: [FinancialHealthComponent]
    public let missingDataWarnings: [String]
    public let recommendations: [String]
}

/// Computes an explainable 0–100 financial health score without penalizing missing data silently.
public struct FinancialHealthScorer: Sendable {
    public init() {}

    /// Scores available dimensions and re-normalizes weights when optional data is missing.
    public func evaluate(_ input: FinancialHealthInput) -> FinancialHealthReport {
        var components: [FinancialHealthComponent] = []
        var warnings: [String] = []
        var recommendations: [String] = []

        let savings = scoreSavings(
            input.savingsRatePercent,
            warnings: &warnings,
            recs: &recommendations
        )
        let budget = scoreBudget(
            input.budgetAdherencePercent,
            warnings: &warnings,
            recs: &recommendations
        )
        let debt = scoreDebt(input.debtToIncomePercent, warnings: &warnings, recs: &recommendations)
        let reserve = scoreReserve(
            input.emergencyFundMonths,
            warnings: &warnings,
            recs: &recommendations
        )
        let cashflow = scoreCashflow(
            input.positiveCashflowMonthsRatio,
            warnings: &warnings,
            recs: &recommendations
        )

        components = [savings, budget, debt, reserve, cashflow]

        var weightedSum = Decimal.zero
        var totalWeight = Decimal.zero
        for component in components {
            if let score = component.score {
                weightedSum += Decimal(score) * component.weight
                totalWeight += component.weight
            }
        }
        let overall = totalWeight > 0
            ? Int(NSDecimalNumber(decimal: weightedSum / totalWeight).doubleValue.rounded())
            : 0

        return FinancialHealthReport(
            overallScore: min(100, max(0, overall)),
            components: components,
            missingDataWarnings: warnings,
            recommendations: recommendations
        )
    }

    private func scoreSavings(
        _ rate: Decimal?,
        warnings: inout [String],
        recs: inout [String]
    ) -> FinancialHealthComponent {
        guard let rate else {
            warnings.append("Savings rate unavailable; excluded from score weight.")
            return FinancialHealthComponent(
                name: "Savings",
                weight: 0.25,
                score: nil,
                summary: "No data"
            )
        }
        let score = clampScore((rate / 20) * 100)
        if score < 70 { recs.append("Aim to lift your monthly savings rate toward 20%.") }
        return FinancialHealthComponent(
            name: "Savings",
            weight: 0.25,
            score: score,
            summary: "\(rate)% saved"
        )
    }

    private func scoreBudget(
        _ adherence: Decimal?,
        warnings: inout [String],
        recs: inout [String]
    ) -> FinancialHealthComponent {
        guard let adherence else {
            warnings.append("Budget adherence unavailable; excluded from score weight.")
            return FinancialHealthComponent(
                name: "Budget",
                weight: 0.20,
                score: nil,
                summary: "No data"
            )
        }
        let score = clampScore(adherence)
        if score < 75 { recs.append("Review overspent categories to improve budget adherence.") }
        return FinancialHealthComponent(
            name: "Budget",
            weight: 0.20,
            score: score,
            summary: "\(adherence)% on target"
        )
    }

    private func scoreDebt(
        _ dti: Decimal?,
        warnings: inout [String],
        recs: inout [String]
    ) -> FinancialHealthComponent {
        guard let dti else {
            warnings.append("Debt-to-income ratio unavailable; excluded from score weight.")
            return FinancialHealthComponent(
                name: "Debt",
                weight: 0.20,
                score: nil,
                summary: "No data"
            )
        }
        let score = clampScore(100 - max(0, dti - 10) * 2)
        if score < 70 { recs.append("Reduce high-interest debt to lower debt-to-income pressure.") }
        return FinancialHealthComponent(
            name: "Debt",
            weight: 0.20,
            score: score,
            summary: "\(dti)% DTI"
        )
    }

    private func scoreReserve(
        _ months: Decimal?,
        warnings: inout [String],
        recs: inout [String]
    ) -> FinancialHealthComponent {
        guard let months else {
            warnings.append("Emergency reserve unavailable; excluded from score weight.")
            return FinancialHealthComponent(
                name: "Emergency Reserve",
                weight: 0.20,
                score: nil,
                summary: "No data"
            )
        }
        let score = clampScore((months / 6) * 100)
        if score < 70 { recs.append("Build emergency reserves toward 6 months of core expenses.") }
        return FinancialHealthComponent(
            name: "Emergency Reserve",
            weight: 0.20,
            score: score,
            summary: "\(months) months"
        )
    }

    private func scoreCashflow(
        _ ratio: Decimal?,
        warnings: inout [String],
        recs: inout [String]
    ) -> FinancialHealthComponent {
        guard let ratio else {
            warnings.append("Cash-flow stability unavailable; excluded from score weight.")
            return FinancialHealthComponent(
                name: "Cash-flow Stability",
                weight: 0.15,
                score: nil,
                summary: "No data"
            )
        }
        let score = clampScore(ratio * 100)
        if score <
            70 { recs.append("Smooth variable expenses to increase positive cash-flow months.") }
        return FinancialHealthComponent(
            name: "Cash-flow Stability",
            weight: 0.15,
            score: score,
            summary: "Stability tracked"
        )
    }

    private func clampScore(_ value: Decimal) -> Int {
        let doubleValue = NSDecimalNumber(decimal: value).doubleValue.rounded()
        return min(100, max(0, Int(doubleValue)))
    }
}
