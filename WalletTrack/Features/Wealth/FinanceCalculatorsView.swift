import SwiftUI
import WalletCore

/// Interactive Sri Lankan personal finance calculators using `Decimal` arithmetic
/// and explicit compounding/tax conventions.
public struct FinanceCalculatorsView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case loan = "Loan / Lease"
        case fixedDeposit = "Fixed Deposit"
        case inflation = "Inflation"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .loan
    @State private var principalText = "1000000"
    @State private var rateText = "12"
    @State private var monthsText = "36"
    @State private var taxText = "5"
    @State private var yearsText = "5"

    private let calculator = SriLankanFinanceCalculators()

    public init() {}

    public var body: some View {
        Form {
            Section {
                Picker("Calculator", selection: $mode) {
                    ForEach(Mode.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Inputs") {
                LabeledContent("Amount (LKR)") {
                    TextField("Amount", text: $principalText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent(mode == .inflation ? "Inflation (% / yr)" : "Rate (% / yr)") {
                    TextField("Rate", text: $rateText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                if mode == .inflation {
                    LabeledContent("Years") {
                        TextField("Years", text: $yearsText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                } else {
                    LabeledContent("Term (Months)") {
                        TextField("Months", text: $monthsText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                if mode == .fixedDeposit {
                    LabeledContent("Withholding Tax (%)") {
                        TextField("WHT", text: $taxText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }

            Section("Result") {
                resultRows
            }
        }
        .navigationTitle("Finance Calculators")
    }

    @ViewBuilder
    private var resultRows: some View {
        let principal = parseDecimal(principalText)
        let rate = parseDecimal(rateText)
        let months = Int(monthsText) ?? 0

        switch mode {
        case .loan:
            let summary = calculator.loanEMI(
                principal: principal,
                annualInterestRatePercent: rate,
                termMonths: months
            )
            LabeledContent("Monthly EMI") {
                AmountLabel(amount: summary.monthlyInstallment, currencyCode: "LKR", kind: .neutral)
            }
            LabeledContent("Total Interest") {
                AmountLabel(amount: summary.totalInterest, currencyCode: "LKR", kind: .expense)
            }
            LabeledContent("Total Payable") {
                AmountLabel(amount: summary.totalPayable, currencyCode: "LKR", kind: .neutral)
            }
            Text(summary.convention)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)

        case .fixedDeposit:
            let summary = calculator.fixedDepositMaturity(
                principal: principal,
                annualInterestRatePercent: rate,
                termMonths: months,
                withholdingTaxPercent: parseDecimal(taxText)
            )
            LabeledContent("Gross Interest") {
                AmountLabel(amount: summary.grossInterest, currencyCode: "LKR", kind: .income)
            }
            LabeledContent("Withholding Tax") {
                AmountLabel(amount: summary.withholdingTax, currencyCode: "LKR", kind: .expense)
            }
            LabeledContent("Net Maturity") {
                AmountLabel(amount: summary.netMaturityValue, currencyCode: "LKR", kind: .income)
            }
            Text(summary.convention)
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)

        case .inflation:
            let years = Int(yearsText) ?? 0
            let realValue = calculator.inflationAdjustedValue(
                nominalAmount: principal,
                annualInflationPercent: rate,
                years: years
            )
            LabeledContent("Real Purchasing Power") {
                AmountLabel(amount: realValue, currencyCode: "LKR", kind: .neutral)
            }
            Text("Estimate assuming constant annual inflation over the selected period.")
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
        }
    }

    private func parseDecimal(_ raw: String) -> Decimal {
        let cleaned = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: "")
        return Decimal(string: cleaned) ?? 0
    }
}
