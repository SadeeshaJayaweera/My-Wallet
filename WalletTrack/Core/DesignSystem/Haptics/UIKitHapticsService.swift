import SwiftUI
import UIKit
import WalletCore

/// Production `HapticsServicing` implementation backed by UIKit feedback generators.
@MainActor
public final class UIKitHapticsService: HapticsServicing {
    /// Creates a UIKit-backed haptics service.
    public init() {}

    /// Triggers the corresponding UIKit selection, impact, or notification generator
    /// when haptic feedback is enabled in user settings.
    public func trigger(_ event: HapticsEvent) {
        let isEnabled = UserDefaults.standard.object(
            forKey: "wallettrack.hapticsEnabled"
        ) as? Bool ?? true
        guard isEnabled else { return }

        switch event {
        case .selection:
            let generator = UISelectionFeedbackGenerator()
            generator.prepare()
            generator.selectionChanged()
        case .impactLight:
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.prepare()
            generator.impactOccurred()
        case .impactMedium:
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.prepare()
            generator.impactOccurred()
        case .success:
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.success)
        case .warning:
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.warning)
        case .error:
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.error)
        }
    }
}

private struct UIKitHapticsServicePreview: View {
    private let haptics = UIKitHapticsService()

    var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            Button("Trigger Success Haptic") {
                haptics.trigger(.success)
            }
            .frame(minHeight: SpacingTokens.minTapTarget)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    UIKitHapticsServicePreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    UIKitHapticsServicePreview()
        .preferredColorScheme(.dark)
}
