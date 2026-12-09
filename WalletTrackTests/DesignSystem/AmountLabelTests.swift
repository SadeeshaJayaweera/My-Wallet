import SwiftUI
import WalletCore
@testable import WalletTrack
import XCTest

final class AmountLabelTests: XCTestCase {
    func testExpenseDisplaysMinusAndReadsSpentRupees() {
        let label = AmountLabel(
            amount: Decimal(1250),
            currencyCode: "LKR",
            kind: .expense
        )
        XCTAssertEqual(label.formattedDisplayText, "-LKR 1,250.00")
        XCTAssertEqual(label.spokenAccessibilityLabel, "spent 1,250 rupees")
    }

    @MainActor
    func testAmountLabelRendersAcrossColorSchemes() {
        for scheme in [ColorScheme.light, .dark] {
            let view = AmountLabel(amount: Decimal(1250), currencyCode: "LKR", kind: .expense)
                .environment(\.colorScheme, scheme)
            XCTAssertNotNil(ImageRenderer(content: view).uiImage)
        }
    }
}
