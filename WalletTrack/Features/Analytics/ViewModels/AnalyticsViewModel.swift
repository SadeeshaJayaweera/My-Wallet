import Foundation
import Observation
import WalletCore

/// View model powering spending analytics, cashflow summaries, and top merchants.
@Observable
@MainActor
public final class AnalyticsViewModel {
    public private(set) var categorySpend: [CategorySpendSummary] = []
    public private(set) var cashflow = IncomeVsExpenseSummary(income: .zero, expense: .zero)
    public private(set) var topMerchants: [MerchantSpendSummary] = []
    public private(set) var errorMessage: String?

    private let transactionRepository: TransactionRepositoryProtocol
    private let aggregator: AnalyticsAggregator

    public init(
        transactionRepository: TransactionRepositoryProtocol,
        aggregator: AnalyticsAggregator = AnalyticsAggregator()
    ) {
        self.transactionRepository = transactionRepository
        self.aggregator = aggregator
    }

    /// Loads transactions and computes analytics summaries.
    public func load() async {
        do {
            let transactions = try await transactionRepository.fetch(query: TransactionQuery())
            categorySpend = aggregator.spendingByCategory(from: transactions)
            cashflow = aggregator.incomeVsExpense(from: transactions)
            topMerchants = aggregator.topMerchants(from: transactions)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
