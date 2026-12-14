import SwiftUI
import WalletCore

/// Displays all user wallets/accounts, net worth summary, and archive toggle.
public struct AccountsListView: View {
    @State private var viewModel: AccountsViewModel

    /// Creates an accounts list view.
    public init(viewModel: AccountsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                        Text("Net Worth")
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.textSecondary)
                        AmountLabel(
                            amount: viewModel.netWorth.amount,
                            currencyCode: viewModel.netWorth.currency.rawValue,
                            kind: .neutral
                        )
                    }
                    .padding(.vertical, SpacingTokens.xs)
                }

                Section("Accounts") {
                    ForEach(viewModel.accounts) { account in
                        let balance = viewModel.balances[account.id]
                            ?? Money(amount: account.openingBalance, currency: account.currency)
                        HStack(spacing: SpacingTokens.md) {
                            CategoryIcon(
                                systemImage: account.iconName,
                                tint: ColorTokens.accent
                            )
                            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                                Text(account.name)
                                    .font(TypographyTokens.body)
                                    .foregroundStyle(ColorTokens.textPrimary)
                                Text(account.type.rawValue.capitalized)
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                            }
                            Spacer()
                            AmountLabel(
                                amount: balance.amount,
                                currencyCode: balance.currency.rawValue,
                                kind: .neutral
                            )
                        }
                        .swipeActions(edge: .trailing) {
                            Button(account.isArchived ? "Unarchive" : "Archive") {
                                Task { await viewModel.toggleArchive(account) }
                            }
                            .tint(ColorTokens.warning)
                        }
                    }
                }
            }
            .navigationTitle("Wallets")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Toggle("Archived", isOn: $viewModel.showArchived)
                        .onChange(of: viewModel.showArchived) {
                            Task { await viewModel.load() }
                        }
                }
            }
            .task {
                await viewModel.load()
            }
        }
    }
}

#Preview("Light") {
    let repo = InMemoryAccountRepository(initialAccounts: DefaultSeedData.accounts())
    let txRepo = InMemoryTransactionRepository()
    let settings = InMemoryCurrencySettingsStore()
    AccountsListView(
        viewModel: AccountsViewModel(
            accountRepository: repo,
            transactionRepository: txRepo,
            settingsStore: settings
        )
    )
}
