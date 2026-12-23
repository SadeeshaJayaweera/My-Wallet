import SwiftUI
import WalletAI
import WalletCore
import WalletForecasting
import WalletIntelligence

/// Next-generation WalletTrack 2.0 home dashboard displaying live net worth,
/// monthly cash flow, explainable financial health, 30-day cash-flow forecast,
/// quick actions, and recent transactions from SwiftData repositories.
public struct HomeDashboardView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(AppAppearance.storageKey) private var theme = AppAppearance.system.rawValue

    @State private var currencyCode = "LKR"
    @State private var accounts: [AccountSnapshot] = []
    @State private var categories: [CategorySnapshot] = []
    @State private var recentTransactions: [TransactionSnapshot] = []
    @State private var assetsTotal: Decimal = .zero
    @State private var liabilitiesTotal: Decimal = .zero
    @State private var monthlyIncome: Decimal = .zero
    @State private var monthlyExpense: Decimal = .zero
    @State private var healthReport: FinancialHealthReport?
    @State private var forecastResult: CashFlowForecastResult?
    @State private var isLoading = true
    @State private var showAssistant = false
    @State private var showAddTransaction = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: SpacingTokens.lg) {
                    HeroNetWorthCard(
                        currencyCode: currencyCode,
                        netWorth: netWorth,
                        assetsTotal: assetsTotal,
                        liabilitiesTotal: liabilitiesTotal,
                        savingsRatePercent: savingsRatePercent,
                        isLoading: isLoading
                    )
                    CashFlowBentoRow(
                        currencyCode: currencyCode,
                        monthlyIncome: monthlyIncome,
                        monthlyExpense: monthlyExpense
                    )
                    quickActionsRow
                    if let healthReport {
                        FinancialHealthCard(report: healthReport)
                    }
                    if let forecastResult {
                        CashFlowForecastCard(
                            currencyCode: currencyCode,
                            forecast: forecastResult
                        )
                    }
                    recentActivitySection
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.sm)
            }
            .background(ColorTokens.background)
            .navigationTitle("WalletTrack")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        let isCurrentlyDark = colorScheme == .dark
                        let next: AppAppearance = isCurrentlyDark ? .light : .dark
                        theme = next.rawValue
                        next.applyToAllWindows()
                    } label: {
                        Image(systemName: colorScheme == .dark ? "sun.max.fill" : "moon.fill")
                    }
                    .accessibilityLabel(
                        colorScheme == .dark ? "Switch to Light Mode" : "Switch to Dark Mode"
                    )
                    .accessibilityIdentifier("home.darkModeButton")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAssistant = true
                    } label: {
                        Label("Ask AI", systemImage: "sparkles")
                    }
                    .accessibilityLabel("Open AI Financial Assistant")
                }
            }
            .refreshable {
                await loadDashboard()
            }
            .task {
                await loadDashboard()
            }
            .sheet(isPresented: $showAssistant) {
                AIAssistantSheet(context: buildAIContext())
            }
            .sheet(isPresented: $showAddTransaction) {
                if let defaultAccount = accounts.first {
                    TransactionEditorView(
                        viewModel: TransactionEditorViewModel(
                            defaultAccountID: defaultAccount.id,
                            transactionRepository: dependencies.transactionRepository
                        ),
                        accounts: accounts,
                        categories: categories,
                        onSaved: {
                            showAddTransaction = false
                            Task { await loadDashboard() }
                        }
                    )
                }
            }
        }
    }

    private var netWorth: Decimal {
        assetsTotal - liabilitiesTotal
    }

    private var savingsRatePercent: Decimal? {
        guard monthlyIncome > 0 else { return nil }
        return ((monthlyIncome - monthlyExpense) / monthlyIncome) * 100
    }

    private var quickActionsRow: some View {
        HStack(spacing: SpacingTokens.sm) {
            quickActionButton(title: "Add", systemImage: "plus.circle.fill") {
                showAddTransaction = true
            }
            .disabled(accounts.isEmpty)

            quickActionButton(title: "Ask AI", systemImage: "sparkles") {
                showAssistant = true
            }

            NavigationLink {
                ReviewInboxView(
                    viewModel: ReviewInboxViewModel(
                        messageRepository: dependencies.parsedMessageRepository
                    )
                )
            } label: {
                quickActionTile(title: "Review", systemImage: "tray.fill")
            }
            .buttonStyle(.plain)

            NavigationLink {
                BudgetsAndGoalsView(
                    viewModel: BudgetsAndGoalsViewModel(
                        budgetRepository: dependencies.budgetRepository,
                        goalRepository: dependencies.goalRepository,
                        transactionRepository: dependencies.transactionRepository
                    )
                )
            } label: {
                quickActionTile(title: "Budgets", systemImage: "chart.pie.fill")
            }
            .buttonStyle(.plain)
        }
    }

    private func quickActionButton(
        title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            quickActionTile(title: title, systemImage: systemImage)
        }
        .buttonStyle(.plain)
    }

    private func quickActionTile(title: String, systemImage: String) -> some View {
        VStack(spacing: SpacingTokens.xxs) {
            Image(systemName: systemImage)
                .font(TypographyTokens.titleSmall)
                .foregroundStyle(ColorTokens.accent)
            Text(title)
                .font(TypographyTokens.caption.weight(.medium))
                .foregroundStyle(ColorTokens.textPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: SpacingTokens.minTapTarget + SpacingTokens.md)
        .background(ColorTokens.surface)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            SectionHeader("Recent Activity")
            if recentTransactions.isEmpty {
                WTCard {
                    WTEmptyState(
                        systemImage: "list.bullet.rectangle.portrait",
                        title: "No Transactions Yet",
                        message: "Add an expense or paste a bank SMS to start tracking."
                    )
                }
            } else {
                WTCard {
                    VStack(spacing: SpacingTokens.sm) {
                        ForEach(recentTransactions) { tx in
                            let category = categories.first { $0.id == tx.categoryID }
                            let account = accounts.first { $0.id == tx.accountID }
                            TransactionRowView(
                                transaction: tx,
                                categoryName: category?.name ?? "Uncategorized",
                                categoryIconName: category?.iconName ?? "tag",
                                accountName: account?.name ?? ""
                            )
                            if tx.id != recentTransactions.last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }

    private func buildAIContext() -> DeterministicFinancialContext {
        DeterministicFinancialContext(
            currencyCode: currencyCode,
            netWorth: netWorth,
            monthlyIncome: monthlyIncome,
            monthlyExpense: monthlyExpense,
            totalDebt: liabilitiesTotal,
            financialHealthScore: healthReport?.overallScore
        )
    }

    private func loadDashboard() async {
        isLoading = true
        defer { isLoading = false }

        currencyCode = dependencies.currencySettingsStore.load().defaultCurrency.rawValue
        accounts = await (try? dependencies.accountRepository
            .fetchAll(includeArchived: false)) ?? []
        categories = await (try? dependencies.categoryRepository.fetchAll(kind: nil)) ?? []
        let allTransactions = await (try? dependencies.transactionRepository
            .fetch(query: TransactionQuery())) ?? []
        recentTransactions = Array(allTransactions.prefix(5))

        let balances = accounts.map { account in
            (
                type: account.type,
                balance: AccountBalanceCalculator.balance(
                    for: account,
                    transactions: allTransactions
                ).amount
            )
        }
        let summary = NetWorthCalculator().summarize(accountBalances: balances)
        assetsTotal = summary.assets
        liabilitiesTotal = summary.liabilities

        let calendar = Calendar.current
        let monthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: Date())
        ) ?? Date()
        let flow = AnalyticsAggregator().incomeVsExpense(
            from: allTransactions.filter { $0.occurredAt >= monthStart }
        )
        monthlyIncome = flow.income
        monthlyExpense = flow.expense

        let cashflowRatio: Decimal? = monthlyIncome > 0
            ? (monthlyIncome >= monthlyExpense ? 1 : 0)
            : nil
        healthReport = FinancialHealthScorer().evaluate(
            FinancialHealthInput(
                savingsRatePercent: savingsRatePercent,
                positiveCashflowMonthsRatio: cashflowRatio
            )
        )
        forecastResult = CashFlowForecaster().forecast(
            CashFlowForecastInput(
                currentBalance: netWorth,
                averageDailyIncome: monthlyIncome / 30,
                averageDailyExpense: monthlyExpense / 30,
                horizonDays: 30
            )
        )
    }
}
