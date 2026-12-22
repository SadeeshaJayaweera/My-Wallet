import Testing
@testable import WalletIntelligence

@Suite("WalletIntelligence Tests")
struct WalletIntelligenceTests {
    @Test("Detects large outlier transactions and near-duplicate charges")
    func anomalyDetection() {
        let records = [
            IntelligenceTransactionRecord(
                merchant: "Keells",
                category: "Groceries",
                amount: 1000,
                occurredAt: .init(timeIntervalSince1970: 100)
            ),
            IntelligenceTransactionRecord(
                merchant: "Keells",
                category: "Groceries",
                amount: 1000,
                occurredAt: .init(timeIntervalSince1970: 160)
            ),
            IntelligenceTransactionRecord(
                merchant: "PickMe",
                category: "Transport",
                amount: 500,
                occurredAt: .init(timeIntervalSince1970: 500)
            ),
            IntelligenceTransactionRecord(
                merchant: "Electronics",
                category: "Shopping",
                amount: 25000,
                occurredAt: .init(timeIntervalSince1970: 900)
            )
        ]
        let anomalies = SpendingAnomalyDetector().detect(in: records)
        #expect(anomalies.contains { $0.kind == .unusuallyLargeTransaction })
        #expect(anomalies.contains { $0.kind == .possibleDuplicate })
    }

    @Test("Scores health report and warns on missing dimensions without punishing")
    func healthScoring() {
        let full = FinancialHealthScorer().evaluate(
            FinancialHealthInput(
                savingsRatePercent: 20,
                budgetAdherencePercent: 95,
                debtToIncomePercent: 10,
                emergencyFundMonths: 6,
                positiveCashflowMonthsRatio: 1
            )
        )
        #expect(full.overallScore >= 95)
        #expect(full.missingDataWarnings.isEmpty)

        let partial = FinancialHealthScorer().evaluate(
            FinancialHealthInput(savingsRatePercent: 20)
        )
        #expect(partial.overallScore == 100)
        #expect(partial.missingDataWarnings.count == 4)
    }
}
