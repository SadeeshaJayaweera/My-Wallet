import Foundation

/// Computes zero-based envelope budgeting ("Ready to Assign") totals.
public struct EnvelopeBudgetCalculator: Sendable {
    public init() {}

    /// Returns unallocated income remaining after assigning amounts to category envelopes.
    public func readyToAssign(totalIncome: Decimal, assignedAmounts: [Decimal]) -> Decimal {
        let assigned = assignedAmounts.reduce(Decimal.zero, +)
        return totalIncome - assigned
    }
}
