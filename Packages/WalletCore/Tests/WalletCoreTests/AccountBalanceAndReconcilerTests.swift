import Testing
@testable import WalletCore

@Suite("AccountBalanceAndReconciler Tests")
struct AccountBalanceAndReconcilerTests {
    @Test
    func calculatesBalanceAcrossIncomeExpenseAndTransfers() {
        let cash = AccountSnapshot(
            name: "Cash",
            type: .cash,
            currency: .lkr,
            openingBalance: 1000
        )
        let bank = AccountSnapshot(
            name: "Bank",
            type: .bank,
            currency: .lkr,
            openingBalance: 5000
        )

        let transactions = [
            TransactionSnapshot(
                kind: .income,
                money: Money(amount: 2000, currency: .lkr),
                accountID: bank.id
            ),
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 300, currency: .lkr),
                accountID: cash.id
            ),
            TransactionSnapshot(
                kind: .transfer,
                money: Money(amount: 500, currency: .lkr),
                accountID: bank.id,
                destinationAccountID: cash.id
            )
        ]

        let cashBalance = AccountBalanceCalculator.balance(for: cash, transactions: transactions)
        let bankBalance = AccountBalanceCalculator.balance(for: bank, transactions: transactions)
        let netWorth = AccountBalanceCalculator.netWorth(
            accounts: [cash, bank],
            transactions: transactions,
            currency: .lkr
        )

        #expect(cashBalance.amount == 1200)
        #expect(bankBalance.amount == 6500)
        #expect(netWorth.amount == 7700)
    }

    @Test
    func reconcilerCreatesAdjustmentOrReturnsNilWhenMatched() {
        let cash = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        #expect(
            AccountReconciler.adjustmentTransaction(
                for: cash,
                currentBalance: 1000,
                targetBalance: 1000
            ) == nil
        )

        let positive = AccountReconciler.adjustmentTransaction(
            for: cash,
            currentBalance: 1000,
            targetBalance: 1250
        )
        #expect(positive?.kind == .income)
        #expect(positive?.money.amount == 250)

        let negative = AccountReconciler.adjustmentTransaction(
            for: cash,
            currentBalance: 1000,
            targetBalance: 800
        )
        #expect(negative?.kind == .expense)
        #expect(negative?.money.amount == 200)
    }
}
