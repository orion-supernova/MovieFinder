import XCTest

final class MovieFinderUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = await MainActor.run { XCUIApplication() }
    }

    @MainActor
    func testBrowseShowsAllCategories() {
        launch()

        XCTAssertTrue(app.staticTexts["Moth & Lamp"].firstMatch.waitForExistence(timeout: 5))

        tab("Popular").tap()
        XCTAssertTrue(app.descendants(matching: .any)["feed.popular"].waitForExistence(timeout: 5))

        tab("Top Rated").tap()
        XCTAssertTrue(app.descendants(matching: .any)["feed.topRated"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testFavoritingAMovieAddsItToFavorites() {
        launch()

        let poster = app.descendants(matching: .any)["poster.1"].firstMatch
        XCTAssertTrue(poster.waitForExistence(timeout: 5))
        poster.tap()

        let favoriteButton = app.buttons["favoriteButton"].firstMatch
        XCTAssertTrue(favoriteButton.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Cast"].waitForExistence(timeout: 5))
        favoriteButton.tap()

        tab("Favorites").tap()
        XCTAssertTrue(app.descendants(matching: .any)["poster.1"].firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    func testTappingCastMemberShowsTheirMovies() {
        launch()

        let poster = app.descendants(matching: .any)["poster.1"].firstMatch
        XCTAssertTrue(poster.waitForExistence(timeout: 5))
        poster.tap()

        let castMember = app.descendants(matching: .any)["cast.101"].firstMatch
        XCTAssertTrue(castMember.waitForExistence(timeout: 5))
        castMember.tap()

        XCTAssertTrue(app.staticTexts["Known For"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Filmography"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSettingsClearsCache() {
        launch()

        let settings = app.buttons["settingsButton"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()

        let clear = app.buttons["settings.clearCache"].firstMatch
        XCTAssertTrue(clear.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Connected"].exists)
        clear.tap()

        let confirm = app.buttons.matching(NSPredicate(format: "label == %@", "Clear Cache")).element(boundBy: 1)
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()

        let emptied = expectation(for: NSPredicate(format: "isEnabled == false"), evaluatedWith: clear)
        wait(for: [emptied], timeout: 5)
    }

    @MainActor
    func testAccessibilityAudit() throws {
        launch()
        XCTAssertTrue(app.descendants(matching: .any)["poster.1"].firstMatch.waitForExistence(timeout: 5))
        try audit(.all.subtracting(.contrast))

        app.descendants(matching: .any)["poster.1"].firstMatch.tap()
        XCTAssertTrue(app.buttons["favoriteButton"].firstMatch.waitForExistence(timeout: 5))
        try audit(.all.subtracting(.contrast))
        app.buttons["favoriteButton"].firstMatch.tap()

        tab("Favorites").tap()
        XCTAssertTrue(app.descendants(matching: .any)["poster.1"].firstMatch.waitForExistence(timeout: 5))
        try audit()
    }

    @MainActor
    func testRunsInTurkish() {
        app.launchArguments += ["-AppleLanguages", "(tr)", "-AppleLocale", "tr_TR"]
        launch()

        XCTAssertTrue(app.staticTexts["Bugün herkesin izledikleri"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Favoriler"].firstMatch.exists)
    }

    @MainActor
    func testReportAProblemFromSettings() {
        launch()

        let settings = app.buttons["settingsButton"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()

        XCTAssertTrue(app.buttons["settings.clearCache"].firstMatch.waitForExistence(timeout: 5))
        let report = app.buttons["settings.reportProblem"].firstMatch
        for _ in 0..<4 where !report.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(report.waitForExistence(timeout: 5))
        report.tap()

        let openMail = app.buttons["report.openMail"].firstMatch
        XCTAssertTrue(openMail.waitForExistence(timeout: 5))
        XCTAssertFalse(openMail.isEnabled)

        let message = app.textViews["report.message"].firstMatch
        message.tap()
        message.typeText("Posters stay blank on the Popular tab.")
        XCTAssertTrue(openMail.isEnabled)
    }

    @MainActor
    func testWelcomeAsksForKeyWhenMissing() {
        app.launchArguments += ["-show-welcome", "-no-api-key"]
        launch()

        let welcome = app.descendants(matching: .any)["welcome"].firstMatch
        XCTAssertTrue(welcome.waitForExistence(timeout: 5))
        let continueButton = app.buttons["welcome.continue"].firstMatch
        XCTAssertFalse(continueButton.isEnabled)

        let field = app.secureTextFields["welcome.keyField"].firstMatch
        field.tap()
        field.typeText("0123456789abcdef0123456789abcdef")
        XCTAssertTrue(continueButton.isEnabled)
        continueButton.tap()

        XCTAssertTrue(app.descendants(matching: .any)["poster.1"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(welcome.exists)
    }

    @MainActor
    func testWelcomeSkipsKeyWhenConfigured() throws {
        app.launchArguments += ["-show-welcome"]
        launch()

        XCTAssertTrue(app.descendants(matching: .any)["welcome"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.secureTextFields["welcome.keyField"].exists)
        try audit()
        app.buttons["welcome.continue"].firstMatch.tap()

        XCTAssertTrue(app.descendants(matching: .any)["poster.1"].firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    func testFavoritesStartsEmpty() {
        launch()

        tab("Favorites").tap()
        XCTAssertTrue(app.staticTexts["No Favorites Yet"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSearchFindsMovies() {
        launch()

        tab("Search").tap()
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("kite")

        XCTAssertTrue(app.descendants(matching: .any)["searchResult.15"].firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    func testSearchShowsEmptyState() {
        launch()

        tab("Search").tap()
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("zzzz")

        XCTAssertTrue(app.staticTexts["No Results for “zzzz”"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func audit(_ types: XCUIAccessibilityAuditType = .all) throws {
        let tabBar = app.tabBars.firstMatch.exists ? app.tabBars.firstMatch.frame : .null
        try app.performAccessibilityAudit(for: types) { issue in
            guard issue.element != nil else {
                return true
            }
            if issue.auditType == .contrast {
                let isBehindTabBar = issue.element.map { $0.frame.intersects(tabBar) } ?? false
                let isBorderline = issue.compactDescription.localizedStandardContains("nearly passed")
                if isBehindTabBar || isBorderline {
                    return true
                }
            }
            XCTFail("\(issue.auditType): \(issue.compactDescription) (\(issue.detailedDescription)) — \(issue.element?.label ?? "?") at \(issue.element?.frame ?? .zero)")
            return true
        }
    }

    @MainActor
    private func launch() {
        app.launchArguments.insert("-ui-testing", at: 0)
        app.launch()
    }

    @MainActor
    private func tab(_ title: String) -> XCUIElement {
        let tabBarButton = app.tabBars.buttons[title]
        if tabBarButton.exists {
            return tabBarButton
        }
        return app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", title)).firstMatch
    }
}
