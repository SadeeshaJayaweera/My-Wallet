import SwiftUI
import WalletCore

/// Full-width primary action button with 44pt minimum touch target, loading
/// indicator, haptic feedback, and Dynamic Type text wrapping.
public struct PrimaryButton: View {
    private let title: String
    private let systemImage: String?
    private let isLoading: Bool
    private let isDisabled: Bool
    private let haptics: HapticsServicing?
    private let action: () -> Void

    /// Creates a primary call-to-action button.
    public init(
        _ title: String,
        systemImage: String? = nil,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        haptics: HapticsServicing? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.haptics = haptics
        self.action = action
    }

    public var body: some View {
        Button {
            haptics?.trigger(.impactLight)
            action()
        } label: {
            HStack(spacing: SpacingTokens.xs) {
                if isLoading {
                    ProgressView()
                        .tint(ColorTokens.surface)
                } else if let systemImage {
                    Image(systemName: systemImage)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(TypographyTokens.callout)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(ColorTokens.surface)
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.sm)
            .frame(maxWidth: .infinity, minHeight: SpacingTokens.minTapTarget)
            .background(effectiveBackground)
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
        }
        .buttonStyle(.plain)
        .disabled(isDisabled || isLoading)
        .wtAnimation(AnimationTokens.quick, value: isLoading)
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? "Loading" : "")
    }

    private var effectiveBackground: Color {
        (isDisabled || isLoading) ? ColorTokens.textSecondary : ColorTokens.accent
    }
}

private struct PrimaryButtonPreview: View {
    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            PrimaryButton("Save Transaction", systemImage: "checkmark.circle.fill") {}
            PrimaryButton("Saving...", isLoading: true) {}
            PrimaryButton("Disabled", isDisabled: true) {}
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    PrimaryButtonPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    PrimaryButtonPreview()
        .preferredColorScheme(.dark)
}
