import SwiftUI
import WalletCore

/// Root 5-tab navigation container for WalletTrack 2.0:
/// Home, Activity, Insights, Wealth, and Settings.
struct RootTabView: View {
    @Environment(AppDependencies.self) private var dependencies

    var body: some View {
        TabView {
            HomeDashboardView()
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

            WealthHubView()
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

private struct SettingsRootView: View {
    @Environment(AppDependencies.self) private var dependencies

    var body: some View {
        NavigationStack {
            List {
                Section("Preferences & Automation") {
                    NavigationLink("App Settings") {
                        SettingsView()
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
