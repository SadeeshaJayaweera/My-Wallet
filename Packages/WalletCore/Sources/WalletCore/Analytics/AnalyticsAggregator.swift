import Foundation

/// Aggregated spending for a single category.
public struct CategorySpendSummary: Identifiable, Sendable, Equatable {
    public var id: UUID { categoryID }
    public let categoryID: UUID
    public let total: Decimal

    public init(categoryID: UUID, total: Decimal) {
        self.categoryID = categoryID
        self.total = total
    }
}

/// Aggregated income vs expense totals.
public struct IncomeVsExpenseSummary: Sendable, Equatable {
    public let income: Decimal
    public let expense: Decimal
    public var net: Decimal { income - expense }

    public init(income: Decimal, expense: Decimal) {
        self.income = income
        self.expense = expense
    }
}

/// Aggregated spending for a merchant.
public struct MerchantSpendSummary: Identifiable, Sendable, Equatable {
    public var id: String { merchant }
    public let merchant: String
    public let total: Decimal
    public let count: Int

    public init(merchant: String, total: Decimal, count: Int) {
        self.merchant = merchant
        self.total = total
        self.count = count
    }
}

/// Aggregates transactions for analytics charts and insight cards.
public struct AnalyticsAggregator: Sendable {
    public init() {}

    /// Groups expense transactions by category ID, sorted descending by total.
    public func spendingByCategory(
        from transactions: [TransactionSnapshot]
    ) -> [CategorySpendSummary] {
        var totals: [UUID: Decimal] = [:]
        for tx in transactions where tx.kind == .expense {
            guard let categoryID = tx.categoryID else { continue }
            totals[categoryID, default: .zero] += tx.money.amount
        }
        return totals
            .map { CategorySpendSummary(categoryID: $0.key, total: $0.value) }
            .sorted { $0.total > $1.total }
    }

    /// Computes total income, total expense, and net cashflow.
    public func incomeVsExpense(
        from transactions: [TransactionSnapshot]
    ) -> IncomeVsExpenseSummary {
        var income = Decimal.zero
        var expense = Decimal.zero
        for tx in transactions {
            switch tx.kind {
            case .income:
                income += tx.money.amount
            case .expense:
                expense += tx.money.amount
            case .transfer:
                break
            }
        }
        return IncomeVsExpenseSummary(income: income, expense: expense)
    }

    /// Returns top merchants by total expense spend.
    public func topMerchants(
        from transactions: [TransactionSnapshot],
        limit: Int = 5
    ) -> [MerchantSpendSummary] {
        var totals: [String: (total: Decimal, count: Int)] = [:]
        for tx in transactions where tx.kind == .expense {
            let merchant = tx.merchant.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !merchant.isEmpty else {
                continue
            }
            let current = totals[merchant, default: (.zero, 0)]
            totals[merchant] = (current.total + tx.money.amount, current.count + 1)
        }
        return totals
            .map { MerchantSpendSummary(
                merchant: $0.key,
                total: $0.value.total,
                count: $0.value.count
            ) }
            .sorted { $0.total > $1.total }
            .prefix(max(0, limit))
            .map { $0 }
    }
}
