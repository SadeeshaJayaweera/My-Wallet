import Foundation
import Observation
import WalletCore

/// View model managing multiple wallets/accounts, balances, archiving, and reordering.
@Observable
@MainActor
public final class AccountsViewModel {
    public private(set) var accounts: [AccountSnapshot] = []
    public private(set) var balances: [UUID: Money] = [:]
    public private(set) var netWorth: Money = .init(amount: 0, currency: .lkr)
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?

    public var showArchived = false

    private let accountRepository: any AccountRepositoryProtocol
    private let transactionRepository: any TransactionRepositoryProtocol
    private let settingsStore: any CurrencySettingsStoreProtocol

    /// Creates an accounts view model.
    public init(
        accountRepository: any AccountRepositoryProtocol,
        transactionRepository: any TransactionRepositoryProtocol,
        settingsStore: any CurrencySettingsStoreProtocol
    ) {
        self.accountRepository = accountRepository
        self.transactionRepository = transactionRepository
        self.settingsStore = settingsStore
    }

    /// Loads accounts and computes current balances and net worth.
    public func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let fetchedAccounts = try await accountRepository.fetchAll(
                includeArchived: showArchived
            )
            let allTransactions = try await transactionRepository.fetch(query: TransactionQuery())
            let currency = settingsStore.load().defaultCurrency

            var computed: [UUID: Money] = [:]
            for account in fetchedAccounts {
                computed[account.id] = AccountBalanceCalculator.balance(
                    for: account,
                    transactions: allTransactions
                )
            }

            accounts = fetchedAccounts
            balances = computed
            netWorth = AccountBalanceCalculator.netWorth(
                accounts: fetchedAccounts,
                transactions: allTransactions,
                currency: currency
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    /// Saves a new or edited account.
    public func save(_ account: AccountSnapshot) async {
        do {
            try await accountRepository.save(account)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Archives or unarchives an account.
    public func toggleArchive(_ account: AccountSnapshot) async {
        var updated = account
        updated.isArchived.toggle()
        await save(updated)
    }

    /// Reorders accounts after drag-and-drop.
    public func reorder(ids: [UUID]) async {
        do {
            try await accountRepository.reorder(ids: ids)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Reconciles an account to `targetBalance` by inserting an adjustment transaction.
    public func reconcile(_ account: AccountSnapshot, targetBalance: Decimal) async {
        let current = balances[account.id]?.amount ?? account.openingBalance
        guard let adjustment = AccountReconciler.adjustmentTransaction(
            for: account,
            currentBalance: current,
            targetBalance: targetBalance
        ) else {
            return
        }
        do {
            try await transactionRepository.save(adjustment)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
