import SwiftUI

/// App settings screen for currency, cycle start day, security, and SMS automation.
public struct SettingsView: View {
    @AppStorage("wallettrack.biometricLockEnabled") private var biometricLockEnabled = false
    @AppStorage("wallettrack.privacyBlurEnabled") private var privacyBlurEnabled = true
    @AppStorage("wallettrack.firstDayOfMonth") private var firstDayOfMonth = 1

    public init() {}

    public var body: some View {
        Form {
            Section("Budget Cycle") {
                Stepper(
                    "First Day of Month: \(firstDayOfMonth)",
                    value: $firstDayOfMonth,
                    in: 1 ... 28
                )
            }

            Section("Security & Privacy") {
                Toggle("Face ID / Passcode Lock", isOn: $biometricLockEnabled)
                Toggle("App-Switcher Privacy Blur", isOn: $privacyBlurEnabled)
            }

            Section("SMS Capture") {
                NavigationLink("Shortcuts Automation Guide") {
                    ShortcutsAutomationGuideView()
                }
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
