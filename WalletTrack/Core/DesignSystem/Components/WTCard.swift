import SwiftUI

/// Elevated surface container grouping related financial content with
/// semantic padding, radius, and adaptive light/dark elevation shadow.
public struct WTCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme

    private let padding: CGFloat
    private let accessibilityLabelText: String?
    private let content: Content

    /// Creates a styled card container wrapping custom content.
    public init(
        padding: CGFloat = SpacingTokens.md,
        accessibilityLabel: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        accessibilityLabelText = accessibilityLabel
        self.content = content()
    }

    public var body: some View {
        let shadow = ShadowTokens.card
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ColorTokens.surface)
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
            .shadow(
                color: shadow.color(for: colorScheme),
                radius: shadow.radius,
                y: shadow.yOffset
            )
            .modifier(OptionalAccessibilityLabel(label: accessibilityLabelText))
    }
}

private struct OptionalAccessibilityLabel: ViewModifier {
    let label: String?

    func body(content: Content) -> some View {
        if let label {
            content
                .accessibilityElement(children: .combine)
                .accessibilityLabel(label)
        } else {
            content
        }
    }
}

private struct WTCardPreview: View {
    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            WTCard(accessibilityLabel: "Monthly balance summary") {
                VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                    Text("Monthly Spend")
                        .font(TypographyTokens.subheadline)
                        .foregroundStyle(ColorTokens.textSecondary)
                    Text("LKR 24,500.00")
                        .font(TypographyTokens.amountTitle)
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    WTCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    WTCardPreview()
        .preferredColorScheme(.dark)
}
