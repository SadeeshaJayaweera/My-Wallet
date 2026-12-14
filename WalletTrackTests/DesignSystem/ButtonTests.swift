import SwiftUI
import WalletCore
@testable import WalletTrack
import XCTest

final class ButtonTests: XCTestCase {
    @MainActor
    func testPrimaryAndSecondaryButtonsRenderAcrossStates() {
        let haptics = NoopHapticsService()
        let views: [AnyView] = [
            AnyView(PrimaryButton("Save", haptics: haptics) {}),
            AnyView(PrimaryButton("Saving", isLoading: true, haptics: haptics) {}),
            AnyView(PrimaryButton("Disabled", isDisabled: true, haptics: haptics) {}),
            AnyView(SecondaryButton("Cancel", haptics: haptics) {}),
            AnyView(SecondaryButton("Disabled", isDisabled: true, haptics: haptics) {})
        ]

        for view in views {
            XCTAssertNotNil(ImageRenderer(content: view).uiImage)
        }
    }
}
