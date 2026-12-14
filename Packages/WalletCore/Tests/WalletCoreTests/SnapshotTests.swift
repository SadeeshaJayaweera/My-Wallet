import Testing
@testable import WalletCore

@Suite("Domain Snapshot Tests")
struct SnapshotTests {
    @Test
    func accountSnapshotDefaultsAndEquality() throws {
        let lkr = try CurrencyCode("LKR")
        let defaultAccount = AccountSnapshot(name: "Cash", type: .cash)
        let account = AccountSnapshot(
            name: "Main Bank",
            type: .bank,
            currency: lkr,
            openingBalance: 5000,
            colorToken: "accountBlue"
        )

        #expect(account.name == "Main Bank")
        #expect(account.type == .bank)
        #expect(account.openingBalance == 5000)
        #expect(defaultAccount.colorToken == "accent")
        #expect(account.colorToken == "accountBlue")
        #expect(!account.isArchived)
    }

    @Test
    func transactionAndCategorySnapshotsPreserveFields() throws {
        let lkr = try CurrencyCode("LKR")
        let account = AccountSnapshot(
            name: "Cash",
            type: .cash,
            currency: lkr,
            openingBalance: 1000
        )
        let category = CategorySnapshot(
            name: "Food",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense
        )
        let tx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 450, currency: lkr),
            accountID: account.id,
            categoryID: category.id,
            merchant: "Cafe"
        )

        #expect(tx.accountID == account.id)
        #expect(tx.categoryID == category.id)
        #expect(tx.merchant == "Cafe")
        #expect(tx.tagIDs.isEmpty)
    }
}
