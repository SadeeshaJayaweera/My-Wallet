import SwiftUI

/// Root tab navigation container hosting WalletTrack's primary sections.
struct RootTabView: View {
    var body: some View {
        TabView {
            PlaceholderTabView(
                titleKey: "tab.overview",
                systemImage: "chart.pie.fill"
            )
            .tabItem {
                Label(String(localized: "tab.overview"), systemImage: "chart.pie.fill")
            }
            .accessibilityIdentifier("tab.overview")

            PlaceholderTabView(
                titleKey: "tab.transactions",
                systemImage: "list.bullet.rectangle.portrait"
            )
            .tabItem {
                Label(
                    String(localized: "tab.transactions"),
                    systemImage: "list.bullet.rectangle.portrait"
                )
            }
            .accessibilityIdentifier("tab.transactions")

            PlaceholderTabView(
                titleKey: "tab.wallets",
                systemImage: "wallet.pass.fill"
            )
            .tabItem {
                Label(String(localized: "tab.wallets"), systemImage: "wallet.pass.fill")
            }
            .accessibilityIdentifier("tab.wallets")

            PlaceholderTabView(
                titleKey: "tab.settings",
                systemImage: "gearshape.fill"
            )
            .tabItem {
                Label(String(localized: "tab.settings"), systemImage: "gearshape.fill")
            }
            .accessibilityIdentifier("tab.settings")
        }
    }
}

private struct PlaceholderTabView: View {
    let titleKey: String.LocalizationValue
    let systemImage: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label(String(localized: titleKey), systemImage: systemImage)
            } description: {
                Text(String(localized: "app.title"))
            }
            .navigationTitle(String(localized: titleKey))
        }
    }
}

#Preview("Light") {
    RootTabView()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    RootTabView()
        .preferredColorScheme(.dark)
}
