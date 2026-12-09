import SwiftUI
@testable import WalletTrack
import XCTest

final class LoadingSkeletonTests: XCTestCase {
    @MainActor
    func testLoadingSkeletonRendersWithAndWithoutReduceMotion() {
        for reduceMotion in [false, true] {
            let skeleton = LoadingSkeleton(width: 180)
                .environment(\.accessibilityReduceMotion, reduceMotion)
            XCTAssertNotNil(ImageRenderer(content: skeleton).uiImage)
        }
    }
}
