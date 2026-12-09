import SwiftUI
@testable import WalletTrack
import XCTest

final class ProgressRingTests: XCTestCase {
    func testClampsOutOfRangeValuesAndFormatsPercentage() {
        XCTAssertEqual(ProgressRing.clamp(-0.5), 0)
        XCTAssertEqual(ProgressRing.clamp(1.4), 1)
        XCTAssertEqual(ProgressRing.percentageText(for: -0.2), "0%")
        XCTAssertEqual(ProgressRing.percentageText(for: 0.68), "68%")
        XCTAssertEqual(ProgressRing.percentageText(for: 1.5), "100%")
    }

    @MainActor
    func testProgressRingRendersInLightAndDark() {
        for scheme in [ColorScheme.light, .dark] {
            let view = ProgressRing(progress: 0.75)
                .environment(\.colorScheme, scheme)
            XCTAssertNotNil(ImageRenderer(content: view).uiImage)
        }
    }
}
