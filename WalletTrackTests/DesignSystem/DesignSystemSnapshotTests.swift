import SwiftUI
@testable import WalletTrack
import XCTest

final class DesignSystemSnapshotTests: XCTestCase {
    @MainActor
    func testDesignGalleryRendersAcrossSchemesAndAccessibilitySize() {
        #if DEBUG
            let schemes: [ColorScheme] = [.light, .dark]
            for scheme in schemes {
                let gallery = DesignGalleryView()
                    .environment(\.colorScheme, scheme)
                    .environment(\.dynamicTypeSize, .accessibility3)
                    .frame(width: 390, height: 844)

                XCTAssertNotNil(ImageRenderer(content: gallery).uiImage)
            }
        #endif
    }
}
