import SwiftUI

/// First-run onboarding flow introducing offline-first privacy and SMS automation.
public struct OnboardingView: View {
    private let onComplete: () -> Void

    public init(onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
    }

    public var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            Spacer()
            Image(systemName: "wallet.pass.fill")
                .font(.system(size: 56))
                .foregroundStyle(ColorTokens.accent)
            Text("Welcome to WalletTrack")
                .font(TypographyTokens.displayLarge)
                .multilineTextAlignment(.center)
            Text(
                "100% offline-first expense tracking with automatic " +
                    "bank SMS capture via Apple Shortcuts."
            )
            .font(TypographyTokens.body)
            .foregroundStyle(ColorTokens.textSecondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, SpacingTokens.lg)
            Spacer()
            PrimaryButton(title: "Get Started", action: onComplete)
                .padding(.horizontal, SpacingTokens.md)
                .padding(.bottom, SpacingTokens.lg)
        }
    }
}

#Preview {
    OnboardingView {}
}
