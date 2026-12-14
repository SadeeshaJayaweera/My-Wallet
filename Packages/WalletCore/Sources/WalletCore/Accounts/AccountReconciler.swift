import Foundation

/// Builds a reconciliation adjustment transaction when an account's actual
/// balance differs from its computed balance.
public enum AccountReconciler {
    /// Returns an adjustment `TransactionSnapshot` to bring `account` from
    /// `currentBalance` to `targetBalance`, or `nil` if already reconciled.
    public static func adjustmentTransaction(
        for account: AccountSnapshot,
        currentBalance: Decimal,
        targetBalance: Decimal,
        at date: Date = Date()
    ) -> TransactionSnapshot? {
        let delta = targetBalance - currentBalance
        guard delta != 0 else { return nil }

        let kind: TransactionKind = delta > 0 ? .income : .expense
        let amount = abs(delta)

        return TransactionSnapshot(
            kind: kind,
            money: Money(amount: amount, currency: account.currency),
            accountID: account.id,
            merchant: "Balance Reconciliation",
            note: "Adjusted balance to \(targetBalance)",
            occurredAt: date
        )
    }
}
