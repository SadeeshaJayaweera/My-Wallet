import SwiftUI
@testable import WalletTrack
import XCTest

final class WTBadgeTests: XCTestCase {
    @MainActor
    func testAllBadgeVariantsRenderCleanly() {
        for variant in WTBadge.Variant.allCases {
            let badge = WTBadge("Status", variant: variant, systemImage: "tag.fill")
            XCTAssertNotNil(ImageRenderer(content: badge).uiImage)
        }
    }
}
