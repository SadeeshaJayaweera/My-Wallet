import Testing
import WalletCore

@Suite("HapticsService Tests")
struct HapticsServiceTests {
    @Test
    @MainActor
    func noopRecordsTriggeredEventsInOrder() {
        let haptics = NoopHapticsService()
        let events: [HapticsEvent] = [
            .selection,
            .impactLight,
            .impactMedium,
            .success,
            .warning,
            .error
        ]

        for event in events {
            haptics.trigger(event)
        }

        #expect(haptics.triggeredEvents == events)
    }
}
