import Testing
@testable import WalletForecasting

@Suite("WalletForecasting Tests")
struct WalletForecastingTests {
    @Test("Projects 30-day cashflow and flags shortages")
    func cashflowForecastAndShortage() {
        let forecaster = CashFlowForecaster()
        let result = forecaster.forecast(
            CashFlowForecastInput(
                currentBalance: 50000,
                averageDailyIncome: 1000,
                averageDailyExpense: 2000,
                scheduledRecurringBills: 25000,
                horizonDays: 30
            )
        )
        #expect(result.projectedEndBalance == -5000)
        #expect(result.potentialShortage)
        #expect(result.isEstimate)
    }

    @Test("Measures forecast error via MAE backtesting")
    func backtestMAE() {
        let mae = CashFlowForecaster().meanAbsoluteError(
            predicted: [100, 200, 300],
            actual: [110, 190, 330]
        )
        #expect("\(mae)" == "16.67")
    }
}
