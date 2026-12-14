import SwiftUI

/// Step-by-step guide for setting up an Apple Shortcuts Personal Automation per bank sender.
public struct ShortcutsAutomationGuideView: View {
    private let steps: [(title: String, detail: String)] = [
        (
            "1. Open Apple Shortcuts",
            "Go to the Automation tab and tap + to create a Personal Automation."
        ),
        (
            "2. Choose 'Message'",
            "Select 'When I get a message' and enter your bank's Sender ID (e.g. COMBANK)."
        ),
        (
            "3. Select 'Run Immediately'",
            "Disable 'Notify When Run' so transactions log silently in the background."
        ),
        (
            "4. Add 'Log Transaction from Message'",
            "Pass the Shortcut Input (Message Content) into the Message Text field."
        )
    ]

    public init() {}

    public var body: some View {
        List {
            Section("Automatic SMS Capture") {
                ForEach(Array(steps.enumerated()), id: \.offset) { _, step in
                    VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                        Text(step.title)
                            .font(TypographyTokens.headline)
                        Text(step.detail)
                            .font(TypographyTokens.subheadline)
                            .foregroundStyle(ColorTokens.textSecondary)
                    }
                    .padding(.vertical, SpacingTokens.xxs)
                }
            }
        }
        .navigationTitle("SMS Automation Setup")
    }
}

#Preview {
    NavigationStack {
        ShortcutsAutomationGuideView()
    }
}
