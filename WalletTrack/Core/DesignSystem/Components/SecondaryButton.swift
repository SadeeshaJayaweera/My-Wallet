import SwiftUI
import WalletCore

/// Outlined secondary action button supporting Dynamic Type, 44pt minimum hit
/// area, disabled state, and optional haptic feedback.
public struct SecondaryButton: View {
    private let title: String
    private let systemImage: String?
    private let isDisabled: Bool
    private let haptics: HapticsServicing?
    private let action: () -> Void

    /// Creates a secondary outlined action button.
    public init(
        _ title: String,
        systemImage: String? = nil,
        isDisabled: Bool = false,
        haptics: HapticsServicing? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isDisabled = isDisabled
        self.haptics = haptics
        self.action = action
    }

    public var body: some View {
        Button {
            haptics?.trigger(.selection)
            action()
        } label: {
            HStack(spacing: SpacingTokens.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(TypographyTokens.callout)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(isDisabled ? ColorTokens.textSecondary : ColorTokens.accent)
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.sm)
            .frame(maxWidth: .infinity, minHeight: SpacingTokens.minTapTarget)
            .background(ColorTokens.surface)
            .overlay(
                RoundedRectangle(cornerRadius: RadiusTokens.md)
                    .stroke(
                        isDisabled
                            ? ColorTokens.textSecondary.opacity(ColorTokens.subtleBorderOpacity)
                            : ColorTokens.accent,
                        lineWidth: SpacingTokens.borderThin
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .accessibilityLabel(title)
    }
}

private struct SecondaryButtonPreview: View {
    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            SecondaryButton("Import From Clipboard", systemImage: "doc.on.clipboard") {}
            SecondaryButton("Unavailable", isDisabled: true) {}
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    SecondaryButtonPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SecondaryButtonPreview()
        .preferredColorScheme(.dark)
}
