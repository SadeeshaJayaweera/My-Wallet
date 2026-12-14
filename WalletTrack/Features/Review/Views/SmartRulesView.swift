import SwiftUI
import WalletCore

/// Smart merchant-to-category & auto-tagging rules screen.
public struct SmartRulesView: View {
    private let rules: [MerchantCategoryRule]

    public init(rules: [MerchantCategoryRule]) {
        self.rules = rules
    }

    public var body: some View {
        List {
            Section("Active Rules") {
                if rules.isEmpty {
                    WTEmptyState(
                        systemImage: "wand.and.stars",
                        title: "No Smart Rules Yet",
                        message: "Confirming transactions in Review Inbox auto-learns rules here."
                    )
                } else {
                    ForEach(rules) { rule in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Contains \"\(rule.pattern)\"")
                                    .font(TypographyTokens.headline)
                                Text(rule.isAutoLearned ? "Auto-learned" : "Custom rule")
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                            }
                            Spacer()
                            WTBadge(text: "P\(rule.priority)", style: .neutral)
                        }
                    }
                }
            }
        }
        .navigationTitle("Smart Rules")
    }
}
