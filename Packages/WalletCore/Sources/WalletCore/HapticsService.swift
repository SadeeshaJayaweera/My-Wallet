/// Semantic haptic feedback triggers used across interactive WalletTrack controls.
public enum HapticsEvent: Equatable, Sendable {
    /// Subtle tap feedback for selections, chips, and toggles.
    case selection
    /// Light physical impact for primary button presses.
    case impactLight
    /// Medium physical impact for confirmations.
    case impactMedium
    /// Positive notification feedback when an action succeeds.
    case success
    /// Warning notification feedback for cautions or budget thresholds.
    case warning
    /// Error notification feedback for validation or failure states.
    case error
}

/// Protocol abstracting tactile haptic feedback so views remain testable
/// without UIKit side effects.
@MainActor
public protocol HapticsServicing: Sendable {
    /// Triggers tactile feedback corresponding to the given semantic event.
    func trigger(_ event: HapticsEvent)
}

/// No-op haptics implementation used in unit tests, previews, and headless flows.
@MainActor
public final class NoopHapticsService: HapticsServicing {
    /// Recorded sequence of events triggered on this instance for assertions.
    public private(set) var triggeredEvents: [HapticsEvent] = []

    /// Creates a no-op haptics recorder.
    public init() {}

    /// Records the event without invoking device haptic hardware.
    public func trigger(_ event: HapticsEvent) {
        triggeredEvents.append(event)
    }
}
