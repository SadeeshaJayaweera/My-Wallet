import Testing
@testable import WalletTrack

@Suite("AppAppearance Tests")
struct AppAppearanceTests {
    @Test("Maps stored values to expected appearance modes with system fallback")
    func storedValueMapping() {
        #expect(AppAppearance.from(storedValue: "system") == .system)
        #expect(AppAppearance.from(storedValue: "light") == .light)
        #expect(AppAppearance.from(storedValue: "dark") == .dark)
        #expect(AppAppearance.from(storedValue: "unknown") == .system)
    }

    @Test("Provides expected SwiftUI ColorScheme overrides")
    func colorSchemeMapping() {
        #expect(AppAppearance.system.colorScheme == nil)
        #expect(AppAppearance.light.colorScheme == .light)
        #expect(AppAppearance.dark.colorScheme == .dark)
    }
}
