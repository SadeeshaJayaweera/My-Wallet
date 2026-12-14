import SwiftUI
import WalletCore
@testable import WalletTrack
import XCTest

final class CategoryChipTests: XCTestCase {
    @MainActor
    func testCategoryChipRendersSelectedAndUnselected() {
        for selected in [false, true] {
            let view = CategoryChip(
                title: "Groceries",
                systemImage: "cart.fill",
                isSelected: selected,
                haptics: NoopHapticsService()
            ) {}
            XCTAssertNotNil(ImageRenderer(content: view).uiImage)
        }
    }
}
