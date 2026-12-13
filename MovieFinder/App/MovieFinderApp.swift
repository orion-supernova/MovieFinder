import SwiftUI
import TipKit

@main
struct MovieFinderApp: App {
    @State private var model = AppModel(dependencies: .forCurrentProcess())

    init() {
        MovieTips.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .tipViewStyle(AnimatedTipStyle())
        }
        #if os(macOS)
        .defaultSize(width: 1240, height: 820)
        .commands {
            SidebarCommands()
            MovieCommands()
            HelpCommands(feedback: model.feedback)
        }
        #endif

        #if os(macOS)
        Settings {
            NavigationStack {
                SettingsView(showsDoneButton: false)
            }
            .environment(model)
            .frame(width: 500, height: 620)
        }

        Window("Report a Problem", id: HelpCommands.reportWindowID) {
            NavigationStack {
                ReportProblemView()
            }
            .environment(model)
            .frame(minWidth: 460, minHeight: 560)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 520, height: 680)
        #endif
    }
}
