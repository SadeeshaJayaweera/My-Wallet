import SwiftUI
import WalletCore

/// Root 5-tab navigation container for WalletTrack 2.0:
/// Home, Activity, Insights, Wealth, and Settings.
struct RootTabView: View {
    @Environment(AppDependencies.self) private var dependencies

    var body: some View {
        TabView {
            HomeOverviewTab()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .accessibilityIdentifier("tab.home")

            ActivityTab()
                .tabItem {
                    Label("Activity", systemImage: "list.bullet.rectangle.portrait")
                }
                .accessibilityIdentifier("tab.activity")

            InsightsTab()
                .tabItem {
                    Label("Insights", systemImage: "chart.bar.xaxis")
                }
                .accessibilityIdentifier("tab.insights")

            WealthTab()
                .tabItem {
                    Label("Wealth", systemImage: "chart.line.uptrend.xyaxis")
                }
                .accessibilityIdentifier("tab.wealth")

            SettingsRootView()
                .tabItem {
                    Label(String(localized: "tab.settings"), systemImage: "gearshape.fill")
                }
                .accessibilityIdentifier("tab.settings")
        }
    }
}

private struct HomeOverviewTab: View {
    @Environment(AppDependencies.self) private var dependencies
    @State private var accountCount = 0
    @State private var transactionCount = 0

    var body: some View {
        NavigationStack {
            List {
                Section("Snapshot") {
                    LabeledContent("Accounts", value: "\(accountCount)")
                    LabeledContent("Transactions", value: "\(transactionCount)")
                }

                Section("Quick Actions") {
                    NavigationLink("Review Inbox") {
                        ReviewInboxView(
                            viewModel: ReviewInboxViewModel(
                                messageRepository: dependencies.parsedMessageRepository
                            )
                        )
                    }
                    NavigationLink("Budgets & Goals") {
                        BudgetsAndGoalsView(
                            viewModel: BudgetsAndGoalsViewModel(
                                budgetRepository: dependencies.budgetRepository,
                                goalRepository: dependencies.goalRepository,
                                transactionRepository: dependencies.transactionRepository
                            )
                        )
                    }
                    NavigationLink("Categories & Tags") {
                        CategoriesListView(
                            viewModel: CategoriesAndTagsViewModel(
                                categoryRepository: dependencies.categoryRepository,
                                tagRepository: dependencies.tagRepository,
                                transactionRepository: dependencies.transactionRepository
                            )
                        )
                    }
                }
            }
            .navigationTitle("WalletTrack")
            .task {
                accountCount = await (try? dependencies.accountRepository
                    .fetchAll(includeArchived: false).count) ?? 0
                transactionCount = await (try? dependencies.transactionRepository
                    .count(query: TransactionQuery())) ?? 0
            }
        }
    }
}

private struct ActivityTab: View {
    @Environment(AppDependencies.self) private var dependencies

    var body: some View {
        TransactionsListView(
            viewModel: TransactionsListViewModel(
                repository: dependencies.transactionRepository
            )
        )
    }
}

private struct InsightsTab: View {
    @Environment(AppDependencies.self) private var dependencies

    var body: some View {
        AnalyticsView(
            viewModel: AnalyticsViewModel(
                transactionRepository: dependencies.transactionRepository
            )
        )
    }
}

private struct WealthTab: View {
    @Environment(AppDependencies.self) private var dependencies

    var body: some View {
        NavigationStack {
            List {
                Section("Accounts & Net Worth") {
                    NavigationLink("Manage Accounts") {
                        AccountsListView(
                            viewModel: AccountsViewModel(
                                accountRepository: dependencies.accountRepository,
                                transactionRepository: dependencies.transactionRepository,
                                settingsStore: dependencies.currencySettingsStore
                            )
                        )
                    }
                }

                Section("Planning") {
                    NavigationLink("Recurring & Subscriptions") {
                        RecurringListView(
                            viewModel: RecurringViewModel(
                                ruleRepository: dependencies.recurringRuleRepository,
                                transactionRepository: dependencies.transactionRepository
                            )
                        )
                    }
                }
            }
            .navigationTitle("Wealth")
        }
    }
}

private struct SettingsRootView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Preferences & Automation") {
                    NavigationLink("App Settings") {
                        SettingsView()
                    }
                    NavigationLink("Export & Backup") {
                        ExportAndBackupView()
                    }
                    NavigationLink("SMS Automation Setup") {
                        ShortcutsAutomationGuideView()
                    }
                }

                #if DEBUG
                    Section("Developer") {
                        NavigationLink {
                            DesignGalleryView()
                        } label: {
                            Label(
                                String(localized: "ds.gallery.title"),
                                systemImage: "paintpalette.fill"
                            )
                            .frame(minHeight: SpacingTokens.minTapTarget)
                        }
                        .accessibilityIdentifier("debug.designGalleryButton")
                    }
                #endif
            }
            .navigationTitle(String(localized: "tab.settings"))
        }
    }
}
