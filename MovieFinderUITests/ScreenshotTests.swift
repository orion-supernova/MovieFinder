import XCTest

final class ScreenshotTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = true
        try XCTSkipUnless(
            ProcessInfo.processInfo.environment["RUN_SCREENSHOTS"] == "1",
            "Run with TEST_RUNNER_RUN_SCREENSHOTS=1 to capture README screenshots."
        )
    }

    @MainActor
    func testCaptureScreens() {
        let app = XCUIApplication()
        app.launch()

        let hero = app.descendants(matching: .any).matching(identifier: "feed.trending").firstMatch
        _ = hero.waitForExistence(timeout: 10)
        sleep(4)
        capture("01-trending", app)

        app.tabBars.buttons["Top Rated"].tap()
        sleep(4)
        capture("02-top-rated", app)

        let poster = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'poster.'")).firstMatch
        if poster.waitForExistence(timeout: 5) {
            poster.tap()
            _ = app.staticTexts["Cast"].waitForExistence(timeout: 10)
            sleep(3)
            capture("03-detail", app)

            app.buttons["favoriteButton"].firstMatch.tap()
            sleep(1)
        }

        app.tabBars.buttons["Favorites"].tap()
        sleep(3)
        capture("04-favorites", app)

        app.tabBars.buttons["Search"].tap()
        let field = app.searchFields.firstMatch
        if field.waitForExistence(timeout: 5) {
            field.tap()
            field.typeText("Dune")
            sleep(4)
            capture("05-search", app)
        }
    }

    @MainActor
    private func capture(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
