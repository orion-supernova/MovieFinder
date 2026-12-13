import SwiftUI

enum AppTab: Hashable {
    case category(MovieCategory)
    case favorites
    case search
}

struct RootView: View {
    @State private var selection: AppTab = .category(.trending)
    @State private var isPresentingAPIKey = false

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
        #if os(iOS)
        .tabBarMinimizeBehavior(.onScrollDown)
        #endif
        .environment(\.presentAPIKeyEntry, PresentAPIKeyEntryAction { isPresentingAPIKey = true })
        .sheet(isPresented: $isPresentingAPIKey) {
            APIKeyView()
        }
    }
}

struct PresentAPIKeyEntryAction {
    let action: () -> Void

    func callAsFunction() {
        action()
    }
}

extension EnvironmentValues {
    @Entry var presentAPIKeyEntry = PresentAPIKeyEntryAction {}
}

#Preview(traits: .mockData) {
    RootView()
}

#Preview("Missing API Key", traits: .missingKey) {
    RootView()
}
