import SwiftUI

/// Semantic color tokens backed by light/dark Asset Catalog color sets.
public enum ColorTokens {
    /// Primary screen canvas background.
    public static let background = Color("wtBackground")

    /// Elevated card and sheet surface background.
    public static let surface = Color("wtSurface")

    /// High-contrast primary body and heading ink.
    public static let textPrimary = Color("wtTextPrimary")

    /// Secondary metadata and subtitle ink.
    public static let textSecondary = Color("wtTextSecondary")

    /// Positive inflow and credit transaction tint.
    public static let income = Color("wtIncomeGreen")

    /// Outflow and debit expense transaction tint.
    public static let expense = Color("wtExpenseRed")

    /// Account-to-account transfer tint.
    public static let transfer = Color("wtTransferBlue")

    /// Caution, threshold, and review-needed warning tint.
    public static let warning = Color("wtWarning")

    /// Brand accent tint used for primary actions.
    public static let accent = Color.accentColor

    /// Opacity applied to semantic tinted pill and icon backgrounds.
    public static let tintedFillOpacity: Double = 0.14

    /// Opacity applied to hairline card and chip outlines.
    public static let subtleBorderOpacity: Double = 0.22

    /// Opacity applied to shimmer and loading skeleton placeholders.
    public static let skeletonOpacity: Double = 0.20
}

private struct ColorTokensPreview: View {
    private enum PreviewMetrics {
        static let swatchSize: CGFloat = 32
        static let swatchRadius: CGFloat = 6
    }

    private let swatches: [(String, Color)] = [
        ("Background", ColorTokens.background),
        ("Surface", ColorTokens.surface),
        ("Text Primary", ColorTokens.textPrimary),
        ("Text Secondary", ColorTokens.textSecondary),
        ("Income", ColorTokens.income),
        ("Expense", ColorTokens.expense),
        ("Transfer", ColorTokens.transfer),
        ("Warning", ColorTokens.warning),
        ("Accent", ColorTokens.accent)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                ForEach(swatches, id: \.0) { name, color in
                    HStack {
                        RoundedRectangle(cornerRadius: PreviewMetrics.swatchRadius)
                            .fill(color)
                            .frame(
                                width: PreviewMetrics.swatchSize,
                                height: PreviewMetrics.swatchSize
                            )
                        Text(name)
                            .foregroundStyle(ColorTokens.textPrimary)
                        Spacer()
                    }
                }
            }
            .padding()
        }
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    ColorTokensPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ColorTokensPreview()
        .preferredColorScheme(.dark)
}
