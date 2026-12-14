import SwiftUI
@testable import WalletTrack
import XCTest

final class WTCardTests: XCTestCase {
    @MainActor
    func testCardRendersInLightAndDarkModes() {
        for scheme in [ColorScheme.light, .dark] {
            let view = WTCard(accessibilityLabel: "Summary card") {
                Text("Balance")
            }
            .environment(\.colorScheme, scheme)
            .frame(width: 320, height: 120)

            let renderer = ImageRenderer(content: view)
            XCTAssertNotNil(renderer.uiImage)
        }
    }
}
