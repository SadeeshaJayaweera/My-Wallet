import SwiftUI
@testable import WalletTrack
import XCTest

final class ToastBannerTests: XCTestCase {
    @MainActor
    func testAllToastStylesAndOverlayRenderCleanly() {
        for style in ToastBanner.Style.allCases {
            let banner = ToastBanner(message: "Status update", style: style, onDismiss: {})
            XCTAssertNotNil(ImageRenderer(content: banner).uiImage)
        }

        let hosted = Text("Body")
            .wtToast(isPresented: .constant(true), message: "Saved", style: .success)
        XCTAssertNotNil(ImageRenderer(content: hosted).uiImage)
    }
}
