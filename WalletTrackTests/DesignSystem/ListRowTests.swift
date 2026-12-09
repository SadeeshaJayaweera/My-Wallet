import SwiftUI
import WalletCore
@testable import WalletTrack
import XCTest

final class ListRowTests: XCTestCase {
    @MainActor
    func testListRowRendersWithTrailingAmountAndChevron() {
        let transactionRow = ListRow(
            title: "Keells",
            subtitle: "Groceries",
            systemImage: "cart.fill"
        ) {
            AmountLabel(amount: Decimal(1250), currencyCode: "LKR", kind: .expense)
        }
        let navigationRow = ListRow(
            title: "Settings",
            showsChevron: true,
            action: {}
        )

        XCTAssertNotNil(ImageRenderer(content: transactionRow).uiImage)
        XCTAssertNotNil(ImageRenderer(content: navigationRow).uiImage)
    }
}
