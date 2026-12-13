import SwiftUI

@main
struct MovieFinderApp: App {
    @State private var model = AppModel(dependencies: .forCurrentProcess())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
        }
        #if os(macOS)
        .defaultSize(width: 1240, height: 820)
        .commands {
            SidebarCommands()
            MovieCommands()
        }
        #endif

        #if os(macOS)
        Settings {
            APIKeyView()
                .environment(model)
                .frame(width: 480)
        }
        #endif
    }
}
