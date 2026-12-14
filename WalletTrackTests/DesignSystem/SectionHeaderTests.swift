import SwiftUI
@testable import WalletTrack
import XCTest

final class SectionHeaderTests: XCTestCase {
    @MainActor
    func testSectionHeaderRendersWithAndWithoutAction() {
        let simple = SectionHeader("Budgets")
        let withAction = SectionHeader("Recent", actionTitle: "See All") {}

        XCTAssertNotNil(ImageRenderer(content: simple).uiImage)
        XCTAssertNotNil(ImageRenderer(content: withAction).uiImage)
    }
}
