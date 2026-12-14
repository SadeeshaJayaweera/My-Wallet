import Testing
@testable import WalletCore

@Suite("TransactionValidator Tests")
struct TransactionValidatorTests {
    @Test
    func acceptsValidExpenseAndTransfer() throws {
        let cash = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
        let bank = AccountSnapshot(name: "Bank", type: .bank, currency: .lkr)

        let expense = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 250, currency: .lkr),
            accountID: cash.id,
            merchant: "Coffee Shop"
        )
        try TransactionValidator.validate(expense)

        let transfer = TransactionSnapshot(
            kind: .transfer,
            money: Money(amount: 1000, currency: .lkr),
            accountID: cash.id,
            destinationAccountID: bank.id
        )
        try TransactionValidator.validate(transfer)
    }

    @Test
    func rejectsZeroAmountAndInvalidTransfers() {
        let cash = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)

        let zeroExpense = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 0, currency: .lkr),
            accountID: cash.id
        )
        #expect(throws: TransactionValidationError.nonPositiveAmount) {
            try TransactionValidator.validate(zeroExpense)
        }

        let missingDest = TransactionSnapshot(
            kind: .transfer,
            money: Money(amount: 500, currency: .lkr),
            accountID: cash.id
        )
        #expect(throws: TransactionValidationError.missingDestinationAccount) {
            try TransactionValidator.validate(missingDest)
        }

        let sameAccount = TransactionSnapshot(
            kind: .transfer,
            money: Money(amount: 500, currency: .lkr),
            accountID: cash.id,
            destinationAccountID: cash.id
        )
        #expect(throws: TransactionValidationError.sameSourceAndDestinationAccount) {
            try TransactionValidator.validate(sameAccount)
        }
    }
}
