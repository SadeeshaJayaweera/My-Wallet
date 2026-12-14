import SwiftUI

/// Blurs sensitive financial UI when the app is backgrounded or in the app switcher.
public struct PrivacyBlurModifier: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    private let isEnabled: Bool

    public init(isEnabled: Bool) {
        self.isEnabled = isEnabled
    }

    public func body(content: Content) -> some View {
        content
            .blur(radius: isEnabled && scenePhase != .active ? 16 : 0)
            .animation(.easeInOut(duration: 0.2), value: scenePhase)
    }
}

public extension View {
    /// Applies a privacy blur when the app leaves the active foreground state.
    func privacyBlur(enabled: Bool = true) -> some View {
        modifier(PrivacyBlurModifier(isEnabled: enabled))
    }
}
