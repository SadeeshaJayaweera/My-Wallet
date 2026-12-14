import SwiftUI
@testable import WalletTrack
import XCTest

final class LoadingSkeletonTests: XCTestCase {
    @MainActor
    func testLoadingSkeletonRendersAcrossColorSchemes() {
        for scheme in [ColorScheme.light, .dark] {
            let skeleton = LoadingSkeleton(width: 180)
                .environment(\.colorScheme, scheme)
            XCTAssertNotNil(ImageRenderer(content: skeleton).uiImage)
        }
    }

    func testAnimationTokensRespectReduceMotion() {
        XCTAssertNil(AnimationTokens.resolved(AnimationTokens.standard, reduceMotion: true))
        XCTAssertNotNil(AnimationTokens.resolved(AnimationTokens.standard, reduceMotion: false))
    }
}
