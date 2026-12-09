import SwiftUI

/// Circular SF Symbol badge tinted with a semantic category color that scales
/// cleanly with Dynamic Type.
public struct CategoryIcon: View {
    private let systemImage: String
    private let tint: Color
    private let accessibilityLabelText: String?

    @ScaledMetric(relativeTo: .body) private var diameter: CGFloat

    /// Creates a tinted circular category icon badge.
    public init(
        systemImage: String,
        tint: Color = ColorTokens.accent,
        baseSize: CGFloat = SpacingTokens.xl,
        accessibilityLabel: String? = nil
    ) {
        self.systemImage = systemImage
        self.tint = tint
        accessibilityLabelText = accessibilityLabel
        _diameter = ScaledMetric(wrappedValue: baseSize, relativeTo: .body)
    }

    public var body: some View {
        Image(systemName: systemImage)
            .font(TypographyTokens.callout)
            .foregroundStyle(tint)
            .frame(width: diameter, height: diameter)
            .background(tint.opacity(ColorTokens.tintedFillOpacity))
            .clipShape(Circle())
            .modifier(CategoryIconAccessibility(label: accessibilityLabelText))
    }
}

private struct CategoryIconAccessibility: ViewModifier {
    let label: String?

    func body(content: Content) -> some View {
        if let label {
            content
                .accessibilityLabel(label)
                .accessibilityAddTraits(.isImage)
        } else {
            content.accessibilityHidden(true)
        }
    }
}

private struct CategoryIconPreview: View {
    var body: some View {
        HStack(spacing: SpacingTokens.md) {
            CategoryIcon(
                systemImage: "cart.fill",
                tint: ColorTokens.expense,
                accessibilityLabel: "Groceries"
            )
            CategoryIcon(
                systemImage: "banknote.fill",
                tint: ColorTokens.income,
                accessibilityLabel: "Salary"
            )
            CategoryIcon(
                systemImage: "arrow.left.arrow.right",
                tint: ColorTokens.transfer,
                accessibilityLabel: "Transfer"
            )
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surface)
    }
}

#Preview("Light") {
    CategoryIconPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CategoryIconPreview()
        .preferredColorScheme(.dark)
}
