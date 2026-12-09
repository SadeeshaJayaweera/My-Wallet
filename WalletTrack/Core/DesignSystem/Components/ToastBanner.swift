import SwiftUI

/// Non-blocking status banner for confirmations, warnings, and errors.
public struct ToastBanner: View {
    /// Semantic severity determining icon and border/accent tint.
    public enum Style: CaseIterable, Sendable {
        /// Neutral or informational status message.
        case info
        /// Positive confirmation message.
        case success
        /// Caution or budget warning message.
        case warning
        /// Validation or operation failure message.
        case error

        var tint: Color {
            switch self {
            case .info:
                ColorTokens.transfer
            case .success:
                ColorTokens.income
            case .warning:
                ColorTokens.warning
            case .error:
                ColorTokens.expense
            }
        }

        var systemImage: String {
            switch self {
            case .info:
                "info.circle.fill"
            case .success:
                "checkmark.circle.fill"
            case .warning:
                "exclamationmark.triangle.fill"
            case .error:
                "xmark.octagon.fill"
            }
        }
    }

    @Environment(\.colorScheme) private var colorScheme

    private let message: String
    private let style: Style
    private let onDismiss: (() -> Void)?

    /// Creates a styled toast banner with optional dismissal handler.
    public init(
        message: String,
        style: Style = .info,
        onDismiss: (() -> Void)? = nil
    ) {
        self.message = message
        self.style = style
        self.onDismiss = onDismiss
    }

    public var body: some View {
        let shadow = ShadowTokens.floating
        HStack(spacing: SpacingTokens.sm) {
            Image(systemName: style.systemImage)
                .font(TypographyTokens.callout)
                .foregroundStyle(style.tint)
                .accessibilityHidden(true)

            Text(message)
                .font(TypographyTokens.subheadline)
                .foregroundStyle(ColorTokens.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(
                            minWidth: SpacingTokens.minTapTarget,
                            minHeight: SpacingTokens.minTapTarget
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss notification")
            }
        }
        .padding(.leading, SpacingTokens.md)
        .padding(.trailing, onDismiss == nil ? SpacingTokens.md : .zero)
        .padding(.vertical, SpacingTokens.xs)
        .frame(minHeight: SpacingTokens.minTapTarget)
        .background(ColorTokens.surface)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .stroke(
                    style.tint.opacity(ColorTokens.subtleBorderOpacity),
                    lineWidth: SpacingTokens.borderThin
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
        .shadow(
            color: shadow.color(for: colorScheme),
            radius: shadow.radius,
            y: shadow.yOffset
        )
        .accessibilityElement(children: .combine)
    }
}

private struct ToastBannerPreview: View {
    var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            ToastBanner(message: "Transaction saved", style: .success, onDismiss: {})
            ToastBanner(message: "80% of monthly budget used", style: .warning)
            ToastBanner(message: "Could not import alert", style: .error, onDismiss: {})
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    ToastBannerPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ToastBannerPreview()
        .preferredColorScheme(.dark)
}
