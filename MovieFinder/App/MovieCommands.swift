import SwiftUI

extension FocusedValues {
    @Entry var refreshFeed: MovieFeed?
}

#if os(macOS)
struct HelpCommands: Commands {
    static let reportWindowID = "report-problem"

    let feedback: FeedbackStore

    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(after: .help) {
            Button("Report a Problem…") {
                feedback.captureScreen()
                openWindow(id: Self.reportWindowID)
            }
        }
    }
}
#endif

struct MovieCommands: Commands {
    @FocusedValue(\.refreshFeed) private var feed

    var body: some Commands {
        CommandGroup(after: .toolbar) {
            Button("Refresh") {
                Task { await feed?.refresh() }
            }
            .keyboardShortcut("r")
            .disabled(feed == nil)
        }
    }
}
