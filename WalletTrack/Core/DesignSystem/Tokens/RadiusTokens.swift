import SwiftUI

/// Corner radius tokens shared across cards, controls, badges, and pills.
public enum RadiusTokens {
    /// Subtle rounding for compact tags and progress bars (6 pt).
    public static let sm: CGFloat = 6

    /// Standard rounding for buttons, inputs, and list cards (12 pt).
    public static let md: CGFloat = 12

    /// Generous rounding for summary cards and modal sheets (16 pt).
    public static let lg: CGFloat = 16

    /// Full capsule radius for chips and status pills (999 pt).
    public static let pill: CGFloat = 999
}

private struct RadiusTokensPreview: View {
    private enum PreviewMetrics {
        static let boxHeight: CGFloat = 44
    }

    private let radii: [(String, CGFloat)] = [
        ("sm (6)", RadiusTokens.sm),
        ("md (12)", RadiusTokens.md),
        ("lg (16)", RadiusTokens.lg),
        ("pill (999)", RadiusTokens.pill)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: SpacingTokens.sm) {
                ForEach(radii, id: \.0) { label, radius in
                    RoundedRectangle(cornerRadius: radius)
                        .fill(ColorTokens.surface)
                        .overlay(
                            Text(label)
                                .font(TypographyTokens.subheadline)
                                .foregroundStyle(ColorTokens.textPrimary)
                        )
                        .frame(height: PreviewMetrics.boxHeight)
                }
            }
            .padding(SpacingTokens.md)
        }
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    RadiusTokensPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    RadiusTokensPreview()
        .preferredColorScheme(.dark)
}
