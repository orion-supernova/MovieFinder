import Foundation
import Observation

@Observable
final class FeedbackStore {
    var report = ProblemReport()
    private(set) var screenshot: Data?

    let recipient: String

    @ObservationIgnored private let capture: any ScreenCapturing
    @ObservationIgnored private let diagnosticsProvider: () -> Diagnostics

    init(recipient: String, capture: any ScreenCapturing, diagnostics: @escaping () -> Diagnostics) {
        self.recipient = recipient
        self.capture = capture
        self.diagnosticsProvider = diagnostics
    }

    var diagnostics: Diagnostics {
        diagnosticsProvider()
    }

    var attachment: Data? {
        report.includesScreenshot ? screenshot : nil
    }

    var mailtoURL: URL? {
        report.mailtoURL(to: recipient, diagnostics: diagnostics)
    }

    func captureScreen() {
        screenshot = capture.captureKeyWindow()
    }

    func didSend() {
        report = ProblemReport()
        screenshot = nil
    }
}
