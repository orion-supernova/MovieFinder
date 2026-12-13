import SwiftUI

@main
struct MovieFinderWatchApp: App {
    @State private var model = AppModel(dependencies: .forCurrentProcess())

    var body: some Scene {
        WindowGroup {
            WatchRootView()
                .environment(model)
        }
    }
}
