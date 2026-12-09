import SwiftUI

/// Standard animation durations and Reduce Motion helpers.
public enum AnimationTokens {
    /// Micro-interaction duration in seconds (0.15s).
    public static let quickDuration: Double = 0.15

    /// Standard component transition duration in seconds (0.25s).
    public static let standardDuration: Double = 0.25

    /// Emphasized progress or sheet transition duration in seconds (0.40s).
    public static let slowDuration: Double = 0.40

    /// Shimmer cycle duration for loading skeletons in seconds (1.20s).
    public static let shimmerDuration: Double = 1.20

    /// Default auto-dismiss duration for toast banners (3 seconds).
    public static let toastDisplaySeconds: Int = 3

    /// Standard ease-out animation for interactive state changes.
    public static var standard: Animation {
        .easeOut(duration: standardDuration)
    }

    /// Snappy ease-in-out animation for presses and chips.
    public static var quick: Animation {
        .easeInOut(duration: quickDuration)
    }

    /// Smooth progress animation for rings and counters.
    public static var slow: Animation {
        .easeInOut(duration: slowDuration)
    }

    /// Returns `nil` when Reduce Motion is enabled so transitions stay instant.
    public static func resolved(
        _ animation: Animation,
        reduceMotion: Bool
    ) -> Animation? {
        reduceMotion ? nil : animation
    }
}

private struct ReduceMotionAnimationModifier<Value: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let value: Value

    func body(content: Content) -> some View {
        content.animation(
            AnimationTokens.resolved(animation, reduceMotion: reduceMotion),
            value: value
        )
    }
}

public extension View {
    /// Applies a design-system animation that automatically disables under Reduce Motion.
    func wtAnimation(
        _ animation: Animation = AnimationTokens.standard,
        value: some Equatable
    ) -> some View {
        modifier(ReduceMotionAnimationModifier(animation: animation, value: value))
    }
}

private struct AnimationTokensPreview: View {
    private enum PreviewMetrics {
        static let expandedMultiplier: CGFloat = 3
    }

    @State private var expanded = false

    var body: some View {
        VStack(spacing: SpacingTokens.md) {
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .fill(ColorTokens.accent)
                .frame(
                    width: expanded
                        ? SpacingTokens.xxl * PreviewMetrics.expandedMultiplier
                        : SpacingTokens.xxl,
                    height: SpacingTokens.xxl
                )
                .wtAnimation(AnimationTokens.standard, value: expanded)

            Button("Toggle Motion") {
                expanded.toggle()
            }
            .frame(minHeight: SpacingTokens.minTapTarget)
        }
        .padding(SpacingTokens.lg)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    AnimationTokensPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    AnimationTokensPreview()
        .preferredColorScheme(.dark)
}
