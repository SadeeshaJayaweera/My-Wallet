import SwiftUI

/// Dynamic Type typography scale with monospaced-digit variants for amounts.
public enum TypographyTokens {
    /// Prominent screen title style scaling with `.largeTitle`.
    public static let displayLarge = Font.largeTitle.weight(.bold)

    /// Section or card headline scaling with `.title2`.
    public static let titleMedium = Font.title2.weight(.semibold)

    /// Compact header style scaling with `.title3`.
    public static let titleSmall = Font.title3.weight(.semibold)

    /// Primary row and card title scaling with `.headline`.
    public static let headline = Font.headline

    /// Standard body copy scaling with `.body`.
    public static let body = Font.body

    /// Emphasized body copy scaling with `.callout`.
    public static let callout = Font.callout.weight(.medium)

    /// Supporting metadata label scaling with `.subheadline`.
    public static let subheadline = Font.subheadline

    /// Secondary caption style scaling with `.footnote`.
    public static let footnote = Font.footnote

    /// Smallest accessible label scaling with `.caption`.
    public static let caption = Font.caption

    /// Hero currency display using monospaced digits for alignment.
    public static let amountHero = Font.largeTitle.weight(.bold).monospacedDigit()

    /// Medium currency display using monospaced digits for cards.
    public static let amountTitle = Font.title3.weight(.semibold).monospacedDigit()

    /// Inline row currency display using monospaced digits.
    public static let amountBody = Font.body.weight(.semibold).monospacedDigit()

    /// Compact currency display using monospaced digits.
    public static let amountCaption = Font.caption.weight(.medium).monospacedDigit()

    /// Minimum scale factor applied to long currency amounts under tight widths.
    public static let amountMinimumScaleFactor: CGFloat = 0.75
}

private struct TypographyTokensPreview: View {
    private let styles: [(String, Font)] = [
        ("Display Large", TypographyTokens.displayLarge),
        ("Title Medium", TypographyTokens.titleMedium),
        ("Headline", TypographyTokens.headline),
        ("Body", TypographyTokens.body),
        ("Caption", TypographyTokens.caption),
        ("1,250.00 LKR", TypographyTokens.amountHero),
        ("24,890.50 LKR", TypographyTokens.amountBody)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                ForEach(styles, id: \.0) { label, font in
                    Text(label)
                        .font(font)
                        .foregroundStyle(ColorTokens.textPrimary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    TypographyTokensPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    TypographyTokensPreview()
        .preferredColorScheme(.dark)
}
