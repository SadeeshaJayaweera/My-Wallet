import SwiftUI
@testable import WalletTrack
import XCTest

final class SearchFieldTests: XCTestCase {
    @MainActor
    func testSearchFieldRendersEmptyAndPopulatedStates() {
        let empty = SearchField(text: .constant(""))
        let populated = SearchField(text: .constant("Groceries"))

        XCTAssertNotNil(ImageRenderer(content: empty).uiImage)
        XCTAssertNotNil(ImageRenderer(content: populated).uiImage)
    }
}
