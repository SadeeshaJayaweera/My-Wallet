import SwiftUI

/// Shadow elevation tokens adapting opacity between light and dark mode.
public struct ShadowStyle: Sendable {
    /// Blur radius of the elevation shadow.
    public let radius: CGFloat

    /// Vertical offset of the shadow.
    public let yOffset: CGFloat

    /// Shadow opacity in light mode.
    public let lightOpacity: Double

    /// Shadow opacity in dark mode.
    public let darkOpacity: Double

    /// Resolves the shadow color for the active color scheme.
    public func color(for scheme: ColorScheme) -> Color {
        let opacity = scheme == .dark ? darkOpacity : lightOpacity
        return Color.black.opacity(opacity)
    }
}

/// Elevation shadow tokens used across cards and floating banners.
public enum ShadowTokens {
    /// Subtle resting shadow for elevated cards.
    public static let card = ShadowStyle(
        radius: 8,
        yOffset: 2,
        lightOpacity: 0.08,
        darkOpacity: 0.35
    )

    /// Stronger elevation shadow for floating toast banners.
    public static let floating = ShadowStyle(
        radius: 16,
        yOffset: 6,
        lightOpacity: 0.14,
        darkOpacity: 0.50
    )
}

private struct ShadowTokensPreview: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            surfaceCard(label: "Card Shadow", style: ShadowTokens.card)
            surfaceCard(label: "Floating Shadow", style: ShadowTokens.floating)
        }
        .padding(SpacingTokens.lg)
        .background(ColorTokens.background)
    }

    private func surfaceCard(label: String, style: ShadowStyle) -> some View {
        RoundedRectangle(cornerRadius: RadiusTokens.lg)
            .fill(ColorTokens.surface)
            .frame(height: SpacingTokens.xxl)
            .shadow(
                color: style.color(for: colorScheme),
                radius: style.radius,
                y: style.yOffset
            )
            .overlay(
                Text(label)
                    .font(TypographyTokens.headline)
                    .foregroundStyle(ColorTokens.textPrimary)
            )
    }
}

#Preview("Light") {
    ShadowTokensPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ShadowTokensPreview()
        .preferredColorScheme(.dark)
}
