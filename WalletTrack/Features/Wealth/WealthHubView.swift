import SwiftUI
import WalletCore

/// Upgraded Wealth hub surfacing net worth breakdown, accounts, recurring bills,
/// and interactive Sri Lankan loan/FD/inflation calculators.
public struct WealthHubView: View {
    @Environment(AppDependencies.self) private var dependencies

    @State private var currencyCode = "LKR"
    @State private var summary = NetWorthSummary(assets: 0, liabilities: 0)

    public init() {}

    public var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                        Text("Net Worth Summary")
                            .font(TypographyTokens.subheadline)
                            .foregroundStyle(ColorTokens.textSecondary)
                        AmountLabel(
                            amount: summary.netWorth,
                            currencyCode: currencyCode,
                            kind: summary.netWorth >= 0 ? .income : .expense,
                            font: TypographyTokens.amountHero
                        )
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Assets")
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                                AmountLabel(
                                    amount: summary.assets,
                                    currencyCode: currencyCode,
                                    kind: .income,
                                    font: TypographyTokens.amountCaption
                                )
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Liabilities")
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                                AmountLabel(
                                    amount: summary.liabilities,
                                    currencyCode: currencyCode,
                                    kind: .expense,
                                    font: TypographyTokens.amountCaption
                                )
                            }
                        }
                    }
                    .padding(.vertical, SpacingTokens.xs)
                }

                Section("Accounts & Cash Flow") {
                    NavigationLink {
                        AccountsListView(
                            viewModel: AccountsViewModel(
                                accountRepository: dependencies.accountRepository,
                                transactionRepository: dependencies.transactionRepository,
                                settingsStore: dependencies.currencySettingsStore
                            )
                        )
                    } label: {
                        Label("Manage Accounts", systemImage: "wallet.pass.fill")
                    }

                    NavigationLink {
                        RecurringListView(
                            viewModel: RecurringViewModel(
                                ruleRepository: dependencies.recurringRuleRepository,
                                transactionRepository: dependencies.transactionRepository
                            )
                        )
                    } label: {
                        Label("Recurring & Subscriptions", systemImage: "repeat.circle.fill")
                    }
                }

                Section("Planning Tools") {
                    NavigationLink {
                        FinanceCalculatorsView()
                    } label: {
                        Label("Loan, FD & Inflation Calculators", systemImage: "function")
                    }
                }
            }
            .navigationTitle("Wealth")
            .task {
                await loadSummary()
            }
            .refreshable {
                await loadSummary()
            }
        }
    }

    private func loadSummary() async {
        let settings = dependencies.currencySettingsStore.load()
        currencyCode = settings.defaultCurrency.rawValue
        let accounts = await (try? dependencies.accountRepository
            .fetchAll(includeArchived: false)) ?? []
        let transactions = await (try? dependencies.transactionRepository
            .fetch(query: TransactionQuery())) ?? []
        let balances = accounts.map { account in
            (
                type: account.type,
                balance: AccountBalanceCalculator.balance(
                    for: account,
                    transactions: transactions
                ).amount
            )
        }
        summary = NetWorthCalculator().summarize(accountBalances: balances)
    }
}
