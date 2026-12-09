import SwiftUI

/// Compact semantic status pill used for tags, review flags, and account labels.
public struct WTBadge: View {
    /// Semantic visual tone for the badge background and text.
    public enum Variant: CaseIterable, Sendable {
        /// Neutral metadata badge.
        case neutral
        /// Positive income or credit badge.
        case income
        /// Expense or alert badge.
        case expense
        /// Transfer or account movement badge.
        case transfer
        /// Needs-review or threshold warning badge.
        case warning

        var tint: Color {
            switch self {
            case .neutral:
                ColorTokens.textSecondary
            case .income:
                ColorTokens.income
            case .expense:
                ColorTokens.expense
            case .transfer:
                ColorTokens.transfer
            case .warning:
                ColorTokens.warning
            }
        }
    }

    private let text: String
    private let variant: Variant
    private let systemImage: String?

    /// Creates a compact semantic badge pill.
    public init(
        _ text: String,
        variant: Variant = .neutral,
        systemImage: String? = nil
    ) {
        self.text = text
        self.variant = variant
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(spacing: SpacingTokens.xxs) {
            if let systemImage {
                Image(systemName: systemImage)
                    .accessibilityHidden(true)
            }
            Text(text)
                .lineLimit(1)
        }
        .font(TypographyTokens.caption)
        .foregroundStyle(variant.tint)
        .padding(.horizontal, SpacingTokens.xs)
        .padding(.vertical, SpacingTokens.xxs)
        .background(variant.tint.opacity(ColorTokens.tintedFillOpacity))
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.sm))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(text)
    }
}

private struct WTBadgePreview: View {
    var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            WTBadge("Auto", variant: .income, systemImage: "bolt.fill")
            WTBadge("Review", variant: .warning, systemImage: "exclamationmark.triangle.fill")
            WTBadge("Debit", variant: .expense)
            WTBadge("Transfer", variant: .transfer)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surface)
    }
}

#Preview("Light") {
    WTBadgePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    WTBadgePreview()
        .preferredColorScheme(.dark)
}
