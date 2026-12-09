import SwiftUI
@testable import WalletTrack
import XCTest

final class WTEmptyStateTests: XCTestCase {
    @MainActor
    func testEmptyStateRendersWithAndWithoutAction() {
        let basic = WTEmptyState(
            systemImage: "tray",
            title: "Empty",
            message: "Nothing here yet."
        )
        let withAction = WTEmptyState(
            systemImage: "tray",
            title: "Empty",
            message: "Nothing here yet.",
            actionTitle: "Add"
        ) {}

        XCTAssertNotNil(ImageRenderer(content: basic).uiImage)
        XCTAssertNotNil(ImageRenderer(content: withAction).uiImage)
    }
}
