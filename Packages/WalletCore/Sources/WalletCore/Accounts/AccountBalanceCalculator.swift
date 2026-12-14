import Foundation

/// Computes account balances from opening balance and transaction history.
public enum AccountBalanceCalculator {
    /// Returns the current `Money` balance for `account` given `transactions`.
    public static func balance(
        for account: AccountSnapshot,
        transactions: [TransactionSnapshot]
    ) -> Money {
        var total = account.openingBalance
        for tx in transactions {
            switch tx.kind {
            case .income:
                if tx.accountID == account.id {
                    total += tx.money.amount
                }
            case .expense:
                if tx.accountID == account.id {
                    total -= tx.money.amount
                }
            case .transfer:
                if tx.accountID == account.id {
                    total -= tx.money.amount
                }
                if tx.destinationAccountID == account.id {
                    total += tx.money.amount
                }
            }
        }
        return Money(amount: total, currency: account.currency)
    }

    /// Computes total net worth across all non-archived accounts matching `currency`.
    public static func netWorth(
        accounts: [AccountSnapshot],
        transactions: [TransactionSnapshot],
        currency: CurrencyCode
    ) -> Money {
        let total = accounts
            .filter { !$0.isArchived && $0.currency == currency }
            .reduce(Decimal.zero) { partial, account in
                partial + balance(for: account, transactions: transactions).amount
            }
        return Money(amount: total, currency: currency)
    }
}
