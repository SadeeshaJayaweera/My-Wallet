import SwiftUI

/// Layout spacing, stroke, and minimum interactive target tokens on a 4pt grid.
public enum SpacingTokens {
    /// Extra-extra-small spacing (4 pt).
    public static let xxs: CGFloat = 4

    /// Extra-small spacing (8 pt).
    public static let xs: CGFloat = 8

    /// Small spacing (12 pt).
    public static let sm: CGFloat = 12

    /// Standard medium spacing (16 pt).
    public static let md: CGFloat = 16

    /// Large section spacing (24 pt).
    public static let lg: CGFloat = 24

    /// Extra-large layout spacing (32 pt).
    public static let xl: CGFloat = 32

    /// Hero vertical rhythm spacing (48 pt).
    public static let xxl: CGFloat = 48

    /// Apple HIG minimum accessible touch target dimension (44 pt).
    public static let minTapTarget: CGFloat = 44

    /// Hairline border stroke width (1 pt).
    public static let borderThin: CGFloat = 1

    /// Standard icon and badge border stroke width (2 pt).
    public static let borderMedium: CGFloat = 2

    /// Standard circular progress ring stroke width (8 pt).
    public static let ringStroke: CGFloat = 8

    /// Default circular progress ring diameter (64 pt).
    public static let ringDefaultDiameter: CGFloat = 64
}

private struct SpacingTokensPreview: View {
    private let steps: [(String, CGFloat)] = [
        ("xxs (4)", SpacingTokens.xxs),
        ("xs (8)", SpacingTokens.xs),
        ("sm (12)", SpacingTokens.sm),
        ("md (16)", SpacingTokens.md),
        ("lg (24)", SpacingTokens.lg),
        ("xl (32)", SpacingTokens.xl),
        ("minTapTarget (44)", SpacingTokens.minTapTarget),
        ("xxl (48)", SpacingTokens.xxl)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                ForEach(steps, id: \.0) { label, value in
                    HStack(spacing: SpacingTokens.sm) {
                        Rectangle()
                            .fill(ColorTokens.accent)
                            .frame(width: value, height: SpacingTokens.md)
                        Text(label)
                            .font(TypographyTokens.subheadline)
                            .foregroundStyle(ColorTokens.textPrimary)
                        Spacer()
                    }
                }
            }
            .padding(SpacingTokens.md)
        }
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    SpacingTokensPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SpacingTokensPreview()
        .preferredColorScheme(.dark)
}
