import SwiftUI
import WalletCore

/// Accessible list row presenting a leading icon, title, optional subtitle,
/// custom trailing content, optional disclosure chevron, and tap action.
public struct ListRow<Trailing: View>: View {
    private let title: String
    private let subtitle: String?
    private let systemImage: String?
    private let tint: Color
    private let showsChevron: Bool
    private let action: (() -> Void)?
    private let trailing: Trailing

    /// Creates a list row with custom trailing content and optional tap action.
    public init(
        title: String,
        subtitle: String? = nil,
        systemImage: String? = nil,
        tint: Color = ColorTokens.accent,
        showsChevron: Bool = false,
        action: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tint = tint
        self.showsChevron = showsChevron
        self.action = action
        self.trailing = trailing()
    }

    public var body: some View {
        Group {
            if let action {
                Button(action: action) {
                    rowContent
                }
                .buttonStyle(.plain)
            } else {
                rowContent
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var rowContent: some View {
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

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.textSecondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, SpacingTokens.xs)
        .frame(minHeight: SpacingTokens.minTapTarget)
        .contentShape(Rectangle())
    }
}

private struct ListRowPreview: View {
    var body: some View {
        WTCard {
            VStack(spacing: SpacingTokens.xs) {
                ListRow(
                    title: "Keells Super",
                    subtitle: "Groceries • Today",
                    systemImage: "cart.fill",
                    tint: ColorTokens.expense
                ) {
                    AmountLabel(amount: Decimal(1250), currencyCode: "LKR", kind: .expense)
                }
                Divider()
                ListRow(
                    title: "Primary Savings",
                    subtitle: "Commercial Bank •••• 1234",
                    systemImage: "building.columns.fill",
                    tint: ColorTokens.transfer,
                    showsChevron: true,
                    action: {}
                )
            }
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    ListRowPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ListRowPreview()
        .preferredColorScheme(.dark)
}
