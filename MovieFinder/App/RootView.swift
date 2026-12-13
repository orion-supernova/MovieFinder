import SwiftUI

enum AppTab: Hashable {
    case category(MovieCategory)
    case favorites
    case search
}

struct RootView: View {
    @State private var selection: AppTab = .category(.trending)
    @State private var sheet: RootSheet?

    @Environment(FeedbackStore.self) private var feedback
    @Environment(OnboardingStore.self) private var onboarding
    @Environment(CloudSyncStore.self) private var cloudSync
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $selection) {
            TabSection("Browse") {
                ForEach(MovieCategory.allCases) { category in
                    Tab(value: AppTab.category(category)) {
                        CategoryView(category: category)
                    } label: {
                        Label {
                            Text(category.title)
                        } icon: {
                            Image(systemName: category.systemImage)
                        }
                    }
                    .accessibilityIdentifier("tab.\(category.rawValue)")
                }
            }

            Tab("Favorites", systemImage: "heart", value: AppTab.favorites) {
                FavoritesView()
            }
            .accessibilityIdentifier("tab.favorites")

            Tab(value: AppTab.search, role: .search) {
                SearchView()
            }
            .accessibilityIdentifier("tab.search")
        }
        .tabViewStyle(.sidebarAdaptable)
        #if os(macOS)
        .environment(\.sidebarRowSize, .large)
        #endif
        #if os(iOS)
        .tabBarMinimizeBehavior(.onScrollDown)
        #endif
        .environment(\.presentSheet, PresentSheetAction { newSheet in
            if newSheet == .settings {
                feedback.captureScreen()
            }
            sheet = newSheet
        })
        .sheet(item: $sheet) { sheet in
            NavigationStack {
                switch sheet {
                case .settings: SettingsView()
                case .apiKey: APIKeyView()
                case .welcome: WelcomeView()
                }
            }
        }
        .task {
            await cloudSync.refresh()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await cloudSync.refresh() }
            }
        }
        .onChange(of: onboarding.isWelcomePresented, initial: true) { _, isPresented in
            if isPresented {
                sheet = .welcome
            } else {
                MovieTips.isWelcomeCompleted = true
                if sheet == .welcome {
                    sheet = nil
                }
            }
        }
    }
}

enum RootSheet: String, Identifiable {
    case settings
    case apiKey
    case welcome

    var id: Self { self }
}

struct PresentSheetAction {
    let action: (RootSheet) -> Void

    func callAsFunction(_ sheet: RootSheet) {
        action(sheet)
    }
}

extension EnvironmentValues {
    @Entry var presentSheet = PresentSheetAction { _ in }
}

struct SettingsToolbarButton: ViewModifier {
    @Environment(\.presentSheet) private var presentSheet

    func body(content: Content) -> some View {
        #if os(macOS)
        content
        #else
        content.toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    presentSheet(.settings)
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .accessibilityIdentifier("settingsButton")
            }
        }
        #endif
    }
}

extension View {
    func settingsToolbarButton() -> some View {
        modifier(SettingsToolbarButton())
    }
}

#Preview(traits: .mockData) {
    RootView()
}

#Preview("Missing API Key", traits: .missingKey) {
    RootView()
}
