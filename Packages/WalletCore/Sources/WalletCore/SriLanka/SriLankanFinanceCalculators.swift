import Foundation

/// Loan or lease installment calculation output.
public struct LoanInstallmentSummary: Sendable, Equatable {
    public let monthlyInstallment: Decimal
    public let totalPayable: Decimal
    public let totalInterest: Decimal
    public let convention: String
}

/// Fixed deposit maturity summary.
public struct FixedDepositSummary: Sendable, Equatable {
    public let principal: Decimal
    public let grossInterest: Decimal
    public let withholdingTax: Decimal
    public let netMaturityValue: Decimal
    public let convention: String
}

/// Sri Lankan personal finance calculators using `Decimal` arithmetic and explicit conventions.
public struct SriLankanFinanceCalculators: Sendable {
    public init() {}

    /// Computes equal monthly installment (EMI) for a personal loan or vehicle lease.
    public func loanEMI(
        principal: Decimal,
        annualInterestRatePercent: Decimal,
        termMonths: Int
    ) -> LoanInstallmentSummary {
        let convention = "Standard reducing-balance monthly compounding; excludes stamp/bank fees."
        guard principal > 0, termMonths > 0 else {
            return LoanInstallmentSummary(
                monthlyInstallment: 0,
                totalPayable: 0,
                totalInterest: 0,
                convention: convention
            )
        }
        let monthlyRate = annualInterestRatePercent / 100 / 12
        if monthlyRate == 0 {
            let emi = roundCurrency(principal / Decimal(termMonths))
            return LoanInstallmentSummary(
                monthlyInstallment: emi,
                totalPayable: principal,
                totalInterest: 0,
                convention: convention
            )
        }
        var factor = Decimal(1)
        for _ in 0 ..< termMonths {
            factor *= (1 + monthlyRate)
        }
        let emi = roundCurrency(principal * (monthlyRate * factor) / (factor - 1))
        let total = roundCurrency(emi * Decimal(termMonths))
        return LoanInstallmentSummary(
            monthlyInstallment: emi,
            totalPayable: total,
            totalInterest: max(0, total - principal),
            convention: convention
        )
    }

    /// Computes fixed deposit maturity with configurable withholding tax (default 0%).
    public func fixedDepositMaturity(
        principal: Decimal,
        annualInterestRatePercent: Decimal,
        termMonths: Int,
        withholdingTaxPercent: Decimal = 0
    ) -> FixedDepositSummary {
        let convention =
            "Simple annual interest prorated by months/12; WHT applied to gross interest."
        guard principal > 0, termMonths > 0, annualInterestRatePercent >= 0 else {
            return FixedDepositSummary(
                principal: max(0, principal),
                grossInterest: 0,
                withholdingTax: 0,
                netMaturityValue: max(0, principal),
                convention: convention
            )
        }
        let gross = roundCurrency(
            principal * (annualInterestRatePercent / 100) * (Decimal(termMonths) / 12)
        )
        let tax = roundCurrency(gross * max(0, withholdingTaxPercent) / 100)
        let net = roundCurrency(principal + gross - tax)
        return FixedDepositSummary(
            principal: principal,
            grossInterest: gross,
            withholdingTax: tax,
            netMaturityValue: net,
            convention: convention
        )
    }

    /// Computes future value adjusted for annual inflation (real purchasing power).
    public func inflationAdjustedValue(
        nominalAmount: Decimal,
        annualInflationPercent: Decimal,
        years: Int
    ) -> Decimal {
        guard nominalAmount > 0, years > 0 else { return max(0, nominalAmount) }
        var divisor = Decimal(1)
        let factor = 1 + (annualInflationPercent / 100)
        guard factor > 0 else { return 0 }
        for _ in 0 ..< years {
            divisor *= factor
        }
        return roundCurrency(nominalAmount / divisor)
    }

    private func roundCurrency(_ value: Decimal) -> Decimal {
        var input = value
        var output = Decimal()
        NSDecimalRound(&output, &input, 2, .bankers)
        return output
    }
}
