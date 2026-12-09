import SwiftUI

/// Accessible section title header with an optional 44pt trailing action link.
public struct SectionHeader: View {
    private let title: String
    private let actionTitle: String?
    private let action: (() -> Void)?

    /// Creates a section header with an optional trailing action button.
    public init(
        _ title: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        HStack(alignment: .center, spacing: SpacingTokens.sm) {
            Text(title)
                .font(TypographyTokens.headline)
                .foregroundStyle(ColorTokens.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(TypographyTokens.callout)
                        .foregroundStyle(ColorTokens.accent)
                        .padding(.horizontal, SpacingTokens.xs)
                        .frame(minHeight: SpacingTokens.minTapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(actionTitle)
            }
        }
    }
}

private struct SectionHeaderPreview: View {
    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            SectionHeader("Recent Activity", actionTitle: "See All") {}
            SectionHeader("Budgets")
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    SectionHeaderPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SectionHeaderPreview()
        .preferredColorScheme(.dark)
}
