import XCTest

final class TipsUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = await MainActor.run { XCUIApplication() }
    }

    @MainActor
    func testTipsShowOneStepAtATime() {
        app.launchArguments += ["-ui-testing", "-show-tips", "-tips.resetPending", "YES"]
        app.launch()

        expectOnly("Swipe for More")
        drag(from: CGVector(dx: 0.85, dy: 0.34), to: CGVector(dx: 0.15, dy: 0.34))

        expectOnly("Scroll for More")
        drag(from: CGVector(dx: 0.5, dy: 0.8), to: CGVector(dx: 0.5, dy: 0.3))
        drag(from: CGVector(dx: 0.5, dy: 0.3), to: CGVector(dx: 0.5, dy: 0.9))

        expectOnly("Tap for Details")
        openFirstPoster()

        XCTAssertTrue(app.staticTexts["Meet the Cast"].waitForExistence(timeout: 5))
        goBack()
        XCTAssertFalse(app.staticTexts["Tap for Details"].waitForExistence(timeout: 2))

        openFirstPoster()
        goBack()
        expectOnly("Quick Favorites")
    }

    @MainActor
    private func expectOnly(_ title: String) {
        XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 8), "\(title) should show")
        let others = ["Swipe for More", "Scroll for More", "Tap for Details", "Quick Favorites"].filter { $0 != title }
        for other in others {
            XCTAssertFalse(app.staticTexts[other].exists, "\(other) should wait its turn")
        }
    }

    @MainActor
    private func drag(from start: CGVector, to end: CGVector) {
        app.coordinate(withNormalizedOffset: start)
            .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: end))
        sleep(1)
    }

    @MainActor
    private func openFirstPoster() {
        let poster = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'poster.'")).firstMatch
        XCTAssertTrue(poster.waitForExistence(timeout: 5))
        poster.tap()
        XCTAssertTrue(app.buttons["favoriteButton"].firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    private func goBack() {
        drag(from: CGVector(dx: 0.01, dy: 0.5), to: CGVector(dx: 0.9, dy: 0.5))
        XCTAssertTrue(app.descendants(matching: .any)["feed.trending"].waitForExistence(timeout: 5))
    }
}
