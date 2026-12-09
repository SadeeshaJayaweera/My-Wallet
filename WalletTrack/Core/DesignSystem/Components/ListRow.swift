import SwiftUI

/// Accessible list row presenting a leading icon, title, optional subtitle,
/// and 44pt minimum touch height.
public struct ListRow<Trailing: View>: View {
    private let title: String
    private let subtitle: String?
    private let systemImage: String?
    private let tint: Color
    private let trailing: Trailing

    /// Creates a list row with custom trailing content.
    public init(
        title: String,
        subtitle: String? = nil,
        systemImage: String? = nil,
        tint: Color = ColorTokens.accent,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tint = tint
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            if let systemImage {
                CategoryIcon(systemImage: systemImage, tint: tint)
            }

            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(title)
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textPrimary)

                if let subtitle {
                    Text(subtitle)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            trailing
        }
        .padding(.vertical, SpacingTokens.xs)
        .frame(minHeight: SpacingTokens.minTapTarget)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    ListRow(
        title: "Keells Super",
        subtitle: "Groceries • Today",
        systemImage: "cart.fill",
        tint: ColorTokens.expense
    )
    .padding(SpacingTokens.md)
    .background(ColorTokens.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    ListRow(
        title: "Keells Super",
        subtitle: "Groceries • Today",
        systemImage: "cart.fill",
        tint: ColorTokens.expense
    )
    .padding(SpacingTokens.md)
    .background(ColorTokens.surface)
    .preferredColorScheme(.dark)
}
