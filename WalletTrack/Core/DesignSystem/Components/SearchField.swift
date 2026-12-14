import SwiftUI

/// Accessible search input field with 44pt minimum touch height and clear button.
public struct SearchField: View {
    @Binding private var text: String
    private let placeholder: String

    /// Creates a bound search field with customizable placeholder text.
    public init(
        text: Binding<String>,
        placeholder: String = String(localized: "ds.search.placeholder")
    ) {
        _text = text
        self.placeholder = placeholder
    }

    public var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            Image(systemName: "magnifyingglass")
                .font(TypographyTokens.callout)
                .foregroundStyle(ColorTokens.textSecondary)
                .accessibilityHidden(true)

            TextField(placeholder, text: $text)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityLabel(placeholder)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(TypographyTokens.callout)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .frame(
                            minWidth: SpacingTokens.minTapTarget,
                            minHeight: SpacingTokens.minTapTarget
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(String(localized: "ds.search.clear"))
            }
        }
        .padding(.leading, SpacingTokens.sm)
        .padding(.trailing, text.isEmpty ? SpacingTokens.sm : .zero)
        .frame(minHeight: SpacingTokens.minTapTarget)
        .background(ColorTokens.surface)
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .stroke(
                    ColorTokens.textSecondary.opacity(ColorTokens.subtleBorderOpacity),
                    lineWidth: SpacingTokens.borderThin
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
        .wtAnimation(AnimationTokens.quick, value: text.isEmpty)
    }
}

private struct SearchFieldPreview: View {
    @State private var emptyQuery = ""
    @State private var activeQuery = "Keells"

    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            SearchField(text: $emptyQuery)
            SearchField(text: $activeQuery)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    SearchFieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SearchFieldPreview()
        .preferredColorScheme(.dark)
}
