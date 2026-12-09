import WalletCore
@testable import WalletTrack
import XCTest

final class WalletTrackTests: XCTestCase {
    func testAppLoggerUsesExpectedSubsystem() {
        XCTAssertEqual(WalletTrackLogger.app.subsystem, "com.sadeeshajayaweera.wallettrack")
        XCTAssertEqual(WalletTrackLogger.app.category, .app)
    }
}
