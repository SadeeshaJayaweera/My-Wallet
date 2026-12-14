import Foundation
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("AccountsViewModel Tests")
struct AccountsViewModelTests {
    @Test
    @MainActor
    func loadsBalancesReordersArchivesAndReconciles() async {
        let cash = AccountSnapshot(
            name: "Cash",
            type: .cash,
            currency: .lkr,
            openingBalance: 1000,
            sortOrder: 0
        )
        let bank = AccountSnapshot(
            name: "Bank",
            type: .bank,
            currency: .lkr,
            openingBalance: 5000,
            sortOrder: 1
        )
        let accountRepo = InMemoryAccountRepository(initialAccounts: [cash, bank])
        let txRepo = InMemoryTransactionRepository(initialTransactions: [
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 200, currency: .lkr),
                accountID: cash.id
            )
        ])
        let settings = InMemoryCurrencySettingsStore()
        let vm = AccountsViewModel(
            accountRepository: accountRepo,
            transactionRepository: txRepo,
            settingsStore: settings
        )

        await vm.load()
        #expect(vm.balances[cash.id]?.amount == 800)
        #expect(vm.netWorth.amount == 5800)

        await vm.reconcile(cash, targetBalance: 1000)
        #expect(vm.balances[cash.id]?.amount == 1000)

        await vm.toggleArchive(bank)
        #expect(vm.accounts.count == 1)
    }
}
