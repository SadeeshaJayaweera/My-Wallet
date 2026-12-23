import XCTest

final class WalletTrackUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func launchPastOnboarding() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-wallettrack.hasCompletedOnboarding", "YES"]
        app.launch()
        return app
    }

    @MainActor
    func testFirstLaunchShowsOnboardingAndCompletes() {
        let app = XCUIApplication()
        app.launchArguments = ["-wallettrack.hasCompletedOnboarding", "NO"]
        app.launch()

        let getStarted = app.buttons["Get Started"]
        XCTAssertTrue(getStarted.waitForExistence(timeout: 5))
        getStarted.tap()

        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    func testAppLaunchesWithRootTabs() {
        let app = launchPastOnboarding()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        XCTAssertTrue(tabBar.buttons["Home"].exists)
        XCTAssertTrue(tabBar.buttons["Activity"].exists)
        XCTAssertTrue(tabBar.buttons["Insights"].exists)
        XCTAssertTrue(tabBar.buttons["Wealth"].exists)
        XCTAssertTrue(tabBar.buttons["Settings"].exists)
    }

    @MainActor
    func testDarkModeToggleInSettings() {
        let app = launchPastOnboarding()
        let settingsTab = app.tabBars.buttons["Settings"]
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 5))
        settingsTab.tap()

        app.buttons["App Settings"].tap()
        let toggle = app.switches["settings.darkModeToggle"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        toggle.tap()
    }

    @MainActor
    func testOpensFinanceCalculatorsFromWealth() {
        let app = launchPastOnboarding()
        let wealthTab = app.tabBars.buttons["Wealth"]
        XCTAssertTrue(wealthTab.waitForExistence(timeout: 5))
        wealthTab.tap()

        let calcButton = app.buttons["Loan, FD & Inflation Calculators"]
        XCTAssertTrue(calcButton.waitForExistence(timeout: 5))
        calcButton.tap()

        XCTAssertTrue(app.navigationBars["Finance Calculators"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testOpensAIAssistantFromHome() {
        let app = launchPastOnboarding()
        let askAIButton = app.buttons["Open AI Financial Assistant"]
        XCTAssertTrue(askAIButton.waitForExistence(timeout: 5))
        askAIButton.tap()

        XCTAssertTrue(app.navigationBars["Assistant"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testOpensDebugDesignGalleryFromSettings() {
        let app = launchPastOnboarding()
        let settingsTab = app.tabBars.buttons["Settings"]
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 5))
        settingsTab.tap()

        let galleryButton = app.buttons["debug.designGalleryButton"]
        XCTAssertTrue(galleryButton.waitForExistence(timeout: 5))
        galleryButton.tap()

        XCTAssertTrue(app.navigationBars["Design Gallery"].waitForExistence(timeout: 5))
    }
}
