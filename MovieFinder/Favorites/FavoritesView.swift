import SwiftUI

struct FavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        NavigationStack {
            Group {
                if favorites.movies.isEmpty {
                    ContentUnavailableView {
                        Label {
                            Text("No Favorites Yet")
                        } icon: {
                            Image(systemName: "heart")
                                .symbolEffect(.breathe)
                        }
                    } description: {
                        Text("Movies you love will appear here. Tap the heart on any movie to save it.")
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            #if os(macOS)
                            PageTitle("Favorites")
                                .padding(.horizontal, 20)
                            #endif

                            PosterGrid(movies: favorites.movies)

                            CloudSyncStatusView()
                                .font(.subheadline)
                                .padding(16)
                                .frame(maxWidth: 520, alignment: .leading)
                                .background(.fill.quaternary, in: .rect(cornerRadius: 16))
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 20)
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Favorites")
            .hidesToolbarTitleOnMac()
            .movieDestinations()
            .settingsToolbarButton()
        }
        .accessibilityIdentifier("favorites")
    }
}

#Preview(traits: .mockData) {
    FavoritesView()
}
