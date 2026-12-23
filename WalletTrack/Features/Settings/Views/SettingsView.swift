import SwiftUI
import WalletCore

/// Comprehensive app settings for currency, theme, budget cycles, SMS automation, security, and
/// backup.
public struct SettingsView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.colorScheme) private var systemColorScheme
    @AppStorage("wallettrack.defaultCurrency") private var defaultCurrency = "LKR"
    @AppStorage(AppAppearance.storageKey) private var theme = AppAppearance.system.rawValue
    @AppStorage("wallettrack.hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("wallettrack.firstDayOfMonth") private var firstDayOfMonth = 1
    @AppStorage("wallettrack.budgetAlertsEnabled") private var budgetAlertsEnabled = true
    @AppStorage("wallettrack.budgetRolloverDefault") private var budgetRolloverDefault = false
    @AppStorage("wallettrack.autoAcceptThreshold") private var autoAcceptThreshold = 0.80
    @AppStorage("wallettrack.biometricLockEnabled") private var biometricLockEnabled = false
    @AppStorage("wallettrack.privacyBlurEnabled") private var privacyBlurEnabled = true
    @AppStorage("wallettrack.icloudSyncEnabled") private var icloudSyncEnabled = false

    private let supportedCurrencies = ["LKR", "USD", "INR", "EUR", "GBP"]

    public init() {}

    public var body: some View {
        Form {
            Section("Currency & Display") {
                Picker("Default Currency", selection: $defaultCurrency) {
                    ForEach(supportedCurrencies, id: \.self) { code in
                        Text(code).tag(code)
                    }
                }
                .onChange(of: defaultCurrency) { _, newValue in
                    guard let code = try? CurrencyCode(newValue) else { return }
                    var settings = dependencies.currencySettingsStore.load()
                    settings.defaultCurrency = code
                    dependencies.currencySettingsStore.save(settings)
                }
                Toggle("Dark Mode", isOn: darkModeBinding)
                    .accessibilityIdentifier("settings.darkModeToggle")
                Picker("Appearance", selection: $theme) {
                    ForEach(AppAppearance.allCases) { appearance in
                        Label(appearance.displayName, systemImage: appearance.systemImage)
                            .tag(appearance.rawValue)
                    }
                }
                .onChange(of: theme) { _, newValue in
                    AppAppearance.from(storedValue: newValue).applyToAllWindows()
                }
                Toggle("Haptic Feedback", isOn: $hapticsEnabled)
            }

            Section("Budget Cycle & Alerts") {
                Stepper(
                    "First Day of Month: \(firstDayOfMonth)",
                    value: $firstDayOfMonth,
                    in: 1 ... 28
                )
                .onChange(of: firstDayOfMonth) { _, newValue in
                    var settings = dependencies.currencySettingsStore.load()
                    settings.firstDayOfMonth = newValue
                    dependencies.currencySettingsStore.save(settings)
                }
                Toggle("80% & 100% Budget Alerts", isOn: $budgetAlertsEnabled)
                Toggle("Rollover Unused Budget", isOn: $budgetRolloverDefault)
            }

            Section("SMS Capture & Automation") {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text("Auto-Accept Confidence: \(Int(autoAcceptThreshold * 100))%")
                    Slider(value: $autoAcceptThreshold, in: 0.70 ... 0.95, step: 0.05)
                }
                NavigationLink("Shortcuts Automation Guide") {
                    ShortcutsAutomationGuideView()
                }
            }

            Section("Security & Privacy") {
                Toggle("Face ID / Passcode Lock", isOn: $biometricLockEnabled)
                Toggle("App-Switcher Privacy Blur", isOn: $privacyBlurEnabled)
            }

            Section("Data & Backup") {
                NavigationLink("Export & Backup") {
                    ExportAndBackupView()
                }
                Toggle("Private iCloud Sync (Coming Soon)", isOn: $icloudSyncEnabled)
                    .disabled(true)
                Label("100% Offline-First Storage", systemImage: "lock.shield")
                    .foregroundStyle(ColorTokens.textSecondary)
            }
        }
        .navigationTitle("Settings")
    }

    private var darkModeBinding: Binding<Bool> {
        Binding(
            get: {
                switch AppAppearance.from(storedValue: theme) {
                case .dark: true
                case .light: false
                case .system: systemColorScheme == .dark
                }
            },
            set: { isDark in
                let target: AppAppearance = isDark ? .dark : .light
                theme = target.rawValue
                target.applyToAllWindows()
            }
        )
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
