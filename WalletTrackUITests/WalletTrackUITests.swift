import XCTest

final class WalletTrackUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAppLaunchesWithRootTabs() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    func testOpensDebugDesignGalleryFromSettings() {
        let app = XCUIApplication()
        app.launch()

        let settingsTab = app.tabBars.buttons["Settings"]
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 5))
        settingsTab.tap()

        let galleryButton = app.buttons["debug.designGalleryButton"]
        XCTAssertTrue(galleryButton.waitForExistence(timeout: 5))
        galleryButton.tap()

        XCTAssertTrue(app.navigationBars["Design Gallery"].waitForExistence(timeout: 5))
    }
}
