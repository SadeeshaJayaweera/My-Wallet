import Foundation

/// Debt repayment strategy ordering.
public enum DebtPayoffStrategy: String, CaseIterable, Codable, Sendable {
    /// Lowest balance first (behavioral momentum).
    case snowball
    /// Highest annual interest rate first (mathematically minimizes interest).
    case avalanche
}

/// Snapshot of a liability (personal loan, vehicle lease, credit card debt).
public struct DebtAccount: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let name: String
    public let principalBalance: Decimal
    public let annualInterestRatePercent: Decimal
    public let minimumMonthlyPayment: Decimal

    public init(
        id: UUID = UUID(),
        name: String,
        principalBalance: Decimal,
        annualInterestRatePercent: Decimal,
        minimumMonthlyPayment: Decimal
    ) {
        self.id = id
        self.name = name
        self.principalBalance = principalBalance
        self.annualInterestRatePercent = annualInterestRatePercent
        self.minimumMonthlyPayment = minimumMonthlyPayment
    }
}

/// Result of simulating debt payoff across one or more liabilities.
public struct DebtPayoffSimulation: Sendable, Equatable {
    public let strategy: DebtPayoffStrategy
    public let monthsToPayoff: Int
    public let totalInterestPaid: Decimal
    public let totalPaid: Decimal
    public let payoffOrder: [String]
    public let isEstimate: Bool

    public init(
        strategy: DebtPayoffStrategy,
        monthsToPayoff: Int,
        totalInterestPaid: Decimal,
        totalPaid: Decimal,
        payoffOrder: [String],
        isEstimate: Bool = true
    ) {
        self.strategy = strategy
        self.monthsToPayoff = monthsToPayoff
        self.totalInterestPaid = totalInterestPaid
        self.totalPaid = totalPaid
        self.payoffOrder = payoffOrder
        self.isEstimate = isEstimate
    }
}

/// Deterministic snowball & avalanche debt payoff calculator using `Decimal` arithmetic.
public struct DebtPayoffCalculator: Sendable {
    private static let maxMonths = 600

    public init() {}

    /// Simulates payoff timeline and estimated total interest using `strategy`.
    public func simulate(
        debts: [DebtAccount],
        extraMonthlyPayment: Decimal = 0,
        strategy: DebtPayoffStrategy
    ) -> DebtPayoffSimulation {
        var active = debts
            .filter { $0.principalBalance > 0 }
            .map { WorkingDebt(debt: $0, balance: $0.principalBalance) }
        var totalInterest = Decimal.zero
        var totalPaid = Decimal.zero
        var payoffOrder: [String] = []
        var month = 0

        while !active.isEmpty, month < Self.maxMonths {
            month += 1
            active.sort { lhs, rhs in
                switch strategy {
                case .snowball:
                    lhs.balance < rhs.balance
                case .avalanche:
                    lhs.debt.annualInterestRatePercent > rhs.debt.annualInterestRatePercent
                }
            }

            var extraPool = max(0, extraMonthlyPayment)
            for index in active.indices {
                let monthlyRate = active[index].debt.annualInterestRatePercent / 100 / 12
                let interest = roundCurrency(active[index].balance * monthlyRate)
                totalInterest += interest
                active[index].balance += interest

                let minPayment = active[index].debt.minimumMonthlyPayment
                let payment = min(active[index].balance, max(0, minPayment))
                active[index].balance -= payment
                totalPaid += payment
            }

            for index in active.indices where extraPool > 0 && active[index].balance > 0 {
                let extra = min(active[index].balance, extraPool)
                active[index].balance -= extra
                extraPool -= extra
                totalPaid += extra
            }

            let paidOff = active.filter { $0.balance <= 0.01 }
            for item in paidOff {
                payoffOrder.append(item.debt.name)
            }
            active.removeAll { $0.balance <= 0.01 }
        }

        return DebtPayoffSimulation(
            strategy: strategy,
            monthsToPayoff: month,
            totalInterestPaid: roundCurrency(totalInterest),
            totalPaid: roundCurrency(totalPaid),
            payoffOrder: payoffOrder,
            isEstimate: true
        )
    }

    private func roundCurrency(_ value: Decimal) -> Decimal {
        var input = value
        var output = Decimal()
        NSDecimalRound(&output, &input, 2, .bankers)
        return output
    }
}

private struct WorkingDebt {
    let debt: DebtAccount
    var balance: Decimal
}
