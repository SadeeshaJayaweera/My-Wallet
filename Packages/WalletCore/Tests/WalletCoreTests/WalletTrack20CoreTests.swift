import Testing
@testable import WalletCore

@Suite("WalletTrack 2.0 Core Domain, Wealth & Sri Lanka Tests")
struct WalletTrack20CoreTests {
    @Test("Validates split allocations equal parent amount")
    func splitInvariants() throws {
        let valid = [
            SplitAllocation(amount: 600, note: "Groceries"),
            SplitAllocation(amount: 400, note: "Household")
        ]
        try FinancialInvariants.validateSplits(parentAmount: 1000, allocations: valid)

        let mismatch = [SplitAllocation(amount: 500)]
        #expect(throws: FinancialInvariantError.splitTotalMismatch(expected: 1000, actual: 500)) {
            try FinancialInvariants.validateSplits(parentAmount: 1000, allocations: mismatch)
        }
    }

    @Test("Rejects invalid transfers and detects duplicate ingestion")
    func transferAndIdempotency() throws {
        let lkr = try CurrencyCode("LKR")
        let account = AccountSnapshot(name: "Bank", type: .bank, currency: lkr)
        let other = AccountSnapshot(name: "Cash", type: .cash, currency: lkr)

        #expect(throws: FinancialInvariantError.transferMissingDestination) {
            try FinancialInvariants.validateTransfer(
                accountID: account.id,
                destinationAccountID: nil
            )
        }
        #expect(throws: FinancialInvariantError.transferSameAccount) {
            try FinancialInvariants.validateTransfer(
                accountID: account.id,
                destinationAccountID: account.id
            )
        }
        try FinancialInvariants.validateTransfer(
            accountID: account.id,
            destinationAccountID: other.id
        )

        let existing = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 1500, currency: lkr),
            accountID: account.id,
            referenceID: "REF-123"
        )
        let duplicate = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 1500, currency: lkr),
            accountID: account.id,
            referenceID: "REF-123"
        )
        #expect(FinancialInvariants.isDuplicate(candidate: duplicate, existing: [existing]))
    }

    @Test("Avalanche strategy pays no more interest than snowball")
    func debtStrategies() {
        let debts = [
            DebtAccount(
                name: "Small Loan",
                principalBalance: 50000,
                annualInterestRatePercent: 10,
                minimumMonthlyPayment: 5000
            ),
            DebtAccount(
                name: "Card Balance",
                principalBalance: 120_000,
                annualInterestRatePercent: 28,
                minimumMonthlyPayment: 6000
            )
        ]
        let calc = DebtPayoffCalculator()
        let snowball = calc.simulate(debts: debts, extraMonthlyPayment: 5000, strategy: .snowball)
        let avalanche = calc.simulate(debts: debts, extraMonthlyPayment: 5000, strategy: .avalanche)
        #expect(avalanche.totalInterestPaid <= snowball.totalInterestPaid)
        #expect(avalanche.isEstimate)
        #expect(snowball.payoffOrder.first == "Small Loan")
    }

    @Test("FI projection and what-if simulator produce deterministic outputs")
    func wealthAndWhatIf() {
        let fi = FinancialIndependenceCalculator().project(
            annualExpenses: 1_200_000,
            currentNetWorth: 5_000_000,
            monthlyContribution: 100_000
        )
        #expect(fi.targetWealth == 30_000_000)
        #expect((fi.estimatedMonths ?? 0) > 0)

        let sim = WhatIfSimulator().simulate(
            scenarioName: "Cut dining",
            oneTimeCashImpact: -10000,
            monthlyIncomeChange: 0,
            monthlyExpenseChange: -15000
        )
        #expect(sim.monthlyCashflowImpact == 15000)
        #expect(sim.projectedTwelveMonthNetWorthDelta == 170_000)
    }

    @Test("Sri Lankan loan EMI, FD maturity, and inflation calculations")
    func sriLankanCalculators() {
        let calc = SriLankanFinanceCalculators()
        let zeroInterest = calc.loanEMI(
            principal: 120_000,
            annualInterestRatePercent: 0,
            termMonths: 12
        )
        #expect(zeroInterest.monthlyInstallment == 10000)
        #expect(zeroInterest.totalInterest == 0)

        let fd = calc.fixedDepositMaturity(
            principal: 1_000_000,
            annualInterestRatePercent: 10,
            termMonths: 12,
            withholdingTaxPercent: 5
        )
        #expect(fd.grossInterest == 100_000)
        #expect(fd.withholdingTax == 5000)
        #expect(fd.netMaturityValue == 1_095_000)

        let real = calc.inflationAdjustedValue(
            nominalAmount: 110_000,
            annualInflationPercent: 10,
            years: 1
        )
        #expect(real == 100_000)
    }
}
