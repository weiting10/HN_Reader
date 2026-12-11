import XCTest

/// UI tests run with -UITestMockData, so they use the sample stories, not the network.
final class HNReaderUITests: XCTestCase {

    private let firstTitle = "Show HN: I built a tiny SwiftUI reader for Hacker News"

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestMockData", "-AppleLanguages", "(en)"]
        app.launch()
        return app
    }

    @MainActor
    func testTopStoriesListOpensDetailWithComments() {
        let app = launchApp()
        app.buttons["feed-top"].tap()

        let firstStory = app.staticTexts[firstTitle]
        XCTAssertTrue(firstStory.waitForExistence(timeout: 5))
        firstStory.tap()

        XCTAssertTrue(app.navigationBars["Story"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["sample_dev"].exists)
        XCTAssertTrue(app.staticTexts["reader_one"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSavedStoryAppearsInSaved() {
        let app = launchApp()
        app.buttons["feed-top"].tap()
        app.staticTexts[firstTitle].firstMatch.tap()

        let toggle = app.buttons["bookmarkToggle"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        if toggle.label != "Remove from Saved" { toggle.tap() }

        app.navigationBars.buttons.element(boundBy: 0).tap() // back to list
        app.navigationBars.buttons.element(boundBy: 0).tap() // back to home
        app.buttons["savedButton"].tap()
        XCTAssertTrue(app.staticTexts[firstTitle].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSettingsAndAboutOpen() {
        let app = launchApp()
        app.buttons["settingsButton"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.switches["reminderToggle"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["infoButton"].tap()
        XCTAssertTrue(app.navigationBars["About"].waitForExistence(timeout: 5))
    }
}
