import SwiftUI
#if canImport(UIKit)
    import UIKit
#endif

/// User-selected application appearance persisted via `@AppStorage`.
///
/// Applies both SwiftUI `.preferredColorScheme(_:)` and UIKit `overrideUserInterfaceStyle`
/// across all active windows so sheets, navigation bars, tab bars, and alerts update immediately.
public enum AppAppearance: String, CaseIterable, Identifiable, Sendable {
    public static let storageKey = "wallettrack.theme"

    case system
    case light
    case dark

    public var id: String { rawValue }

    /// Localized-ready label for settings pickers and accessibility descriptions.
    public var displayName: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    /// SF Symbol representing this appearance mode.
    public var systemImage: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max.fill"
        case .dark: "moon.fill"
        }
    }

    /// SwiftUI `ColorScheme` override, or `nil` to follow the device setting.
    public var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    #if canImport(UIKit)
        /// UIKit interface style override applied to connected windows.
        public var userInterfaceStyle: UIUserInterfaceStyle {
            switch self {
            case .system: .unspecified
            case .light: .light
            case .dark: .dark
            }
        }

        /// Applies this appearance immediately to every connected window scene.
        @MainActor
        public func applyToAllWindows() {
            for scene in UIApplication.shared.connectedScenes {
                guard let windowScene = scene as? UIWindowScene else { continue }
                for window in windowScene.windows {
                    window.overrideUserInterfaceStyle = userInterfaceStyle
                }
            }
        }
    #endif

    /// Resolves a stored string safely, falling back to `.system` for unknown values.
    public static func from(storedValue: String) -> AppAppearance {
        AppAppearance(rawValue: storedValue) ?? .system
    }
}
