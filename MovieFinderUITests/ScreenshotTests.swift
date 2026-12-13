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

        tab("Top Rated", in: app).tap()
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
            capture("03b-detail-favorited", app)

            let castMember = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'cast.'")).firstMatch
            app.swipeUp()
            if castMember.waitForExistence(timeout: 5) {
                castMember.tap()
                _ = app.staticTexts["Known For"].waitForExistence(timeout: 10)
                sleep(3)
                capture("06-person", app)
                app.swipeUp()
                sleep(2)
                capture("07-person-filmography", app)
            }
        }

    }

    @MainActor
    func testCaptureMoreScreens() {
        let app = XCUIApplication()
        app.launch()
        _ = app.descendants(matching: .any).matching(identifier: "feed.trending").firstMatch.waitForExistence(timeout: 10)
        sleep(2)

        tab("Favorites", in: app).tap()
        sleep(3)
        capture("04-favorites", app)

        tab("Search", in: app).tap()
        let field = app.searchFields.firstMatch
        if field.waitForExistence(timeout: 5) {
            field.tap()
            field.typeText("Dune")
            sleep(4)
            capture("05-search", app)
        }

        tab("Trending", in: app).tap()
        let settings = app.buttons["settingsButton"].firstMatch
        if settings.waitForExistence(timeout: 5) {
            settings.tap()
            sleep(2)
            capture("08-settings", app)
        }
    }

    @MainActor
    func testCaptureTurkish() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(tr)", "-AppleLocale", "tr_TR"]
        app.launch()

        _ = app.descendants(matching: .any).matching(identifier: "feed.trending").firstMatch.waitForExistence(timeout: 10)
        sleep(5)
        capture("09-turkish", app)
    }

    @MainActor
    private func tab(_ title: String, in app: XCUIApplication) -> XCUIElement {
        let tabBarButton = app.tabBars.buttons[title]
        if tabBarButton.exists {
            return tabBarButton
        }
        return app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", title)).firstMatch
    }

    @MainActor
    private func capture(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
