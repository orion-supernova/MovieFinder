import SwiftUI

extension FocusedValues {
    @Entry var refreshFeed: MovieFeed?
}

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
