import Foundation
import Testing
@testable import MovieFinder

@Suite("Problem reports")
struct FeedbackTests {
    private let diagnostics = Diagnostics(appVersion: "1.0 (7)", system: "iOS 27.2", device: "iPhone18,1", language: "tr", sync: "iCloud")

    @Test func requiresAMessage() {
        var report = ProblemReport()
        #expect(!report.canSend)
        report.message = "   \n"
        #expect(!report.canSend)
        report.message = "Posters don't load"
        #expect(report.canSend)
    }

    @Test func buildsSubjectAndBody() {
        let report = ProblemReport(category: .movieInfo, message: "  Wrong runtime for Dune \n")

        #expect(report.subject() == "MovieFinder – Movie Info")
        let body = report.body(diagnostics: diagnostics)
        #expect(body.hasPrefix("Wrong runtime for Dune\n"))
        #expect(body.contains("Device: iPhone18,1"))
        #expect(body.contains("Sync: iCloud"))
    }

    @Test func encodesMailtoLink() throws {
        let report = ProblemReport(category: .bug, message: "Search & filters?")
        let url = try #require(report.mailtoURL(to: "support@example.com", diagnostics: diagnostics))
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))

        #expect(components.scheme == "mailto")
        #expect(components.path == "support@example.com")
        #expect(components.queryItems?.first { $0.name == "subject" }?.value == "MovieFinder – Bug")
        #expect(components.queryItems?.first { $0.name == "body" }?.value?.hasPrefix("Search & filters?") == true)
    }

    @Test func neverIncludesTheAPIKey() {
        let report = ProblemReport(message: "Hello")
        let body = report.body(diagnostics: .current(sync: "Local"))
        #expect(!body.contains("mock-api-key"))
        #expect(!body.localizedCaseInsensitiveContains("api_key"))
    }

    @Test func attachesScreenshotOnlyWhenEnabled() {
        let png = Data([0x89, 0x50, 0x4E, 0x47])
        let store = FeedbackStore(recipient: "support@example.com", capture: StubScreenCapture(data: png)) { diagnostics }

        #expect(store.attachment == nil)
        store.captureScreen()
        #expect(store.attachment == png)
        store.report.includesScreenshot = false
        #expect(store.attachment == nil)
    }

    @Test func resetsAfterSending() {
        let store = FeedbackStore(recipient: "support@example.com", capture: StubScreenCapture(data: Data([1]))) { diagnostics }
        store.captureScreen()
        store.report.message = "Done"

        store.didSend()

        #expect(store.report == ProblemReport())
        #expect(store.screenshot == nil)
    }
}
