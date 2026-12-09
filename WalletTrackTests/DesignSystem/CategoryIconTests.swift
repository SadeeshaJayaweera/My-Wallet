import SwiftUI
@testable import WalletTrack
import XCTest

final class CategoryIconTests: XCTestCase {
    @MainActor
    func testCategoryIconRendersDecorativeAndLabeledVariants() {
        let labeled = CategoryIcon(
            systemImage: "cart.fill",
            tint: ColorTokens.expense,
            accessibilityLabel: "Groceries"
        )
        let decorative = CategoryIcon(systemImage: "cart.fill")

        XCTAssertNotNil(ImageRenderer(content: labeled).uiImage)
        XCTAssertNotNil(ImageRenderer(content: decorative).uiImage)
    }
}
