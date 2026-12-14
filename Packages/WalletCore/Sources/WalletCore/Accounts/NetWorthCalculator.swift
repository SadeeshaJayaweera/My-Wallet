import Foundation

/// Summary of total assets, liabilities, and net worth.
public struct NetWorthSummary: Sendable, Equatable {
    public let assets: Decimal
    public let liabilities: Decimal
    public var netWorth: Decimal { assets - liabilities }

    public init(assets: Decimal, liabilities: Decimal) {
        self.assets = assets
        self.liabilities = liabilities
    }
}

/// Computes net worth and credit card utilization across accounts.
public struct NetWorthCalculator: Sendable {
    public init() {}

    /// Separates positive asset balances from card/loan liabilities.
    public func summarize(
        accountBalances: [(type: AccountType, balance: Decimal)]
    ) -> NetWorthSummary {
        var assets = Decimal.zero
        var liabilities = Decimal.zero
        for entry in accountBalances {
            if entry.type == .card, entry.balance < 0 {
                liabilities += abs(entry.balance)
            } else if entry.balance >= 0 {
                assets += entry.balance
            } else {
                liabilities += abs(entry.balance)
            }
        }
        return NetWorthSummary(assets: assets, liabilities: liabilities)
    }

    /// Computes credit card utilization percentage (`0.0...100.0`).
    public func cardUtilizationPercent(used: Decimal, creditLimit: Decimal) -> Double {
        guard creditLimit > 0, used > 0 else { return 0 }
        let ratio = NSDecimalNumber(decimal: (used / creditLimit) * 100).doubleValue
        return min(100.0, max(0.0, ratio))
    }
}
