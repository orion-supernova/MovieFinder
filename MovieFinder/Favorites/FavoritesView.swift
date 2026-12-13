import SwiftUI

struct FavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        NavigationStack {
            Group {
                if favorites.movies.isEmpty {
                    ContentUnavailableView {
                        Label("No Favorites Yet", systemImage: "heart")
                    } description: {
                        Text("Movies you love will appear here. Tap the heart on any movie to save it.")
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            PosterGrid(movies: favorites.movies)

                            Label {
                                Text(favorites.syncStatus.title)
                            } icon: {
                                Image(systemName: favorites.syncStatus.systemImage)
                            }
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .accessibilityIdentifier("syncStatus")
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Favorites")
            .movieDestinations()
            .settingsToolbarButton()
        }
        .accessibilityIdentifier("favorites")
    }
}

#Preview(traits: .mockData) {
    FavoritesView()
}
