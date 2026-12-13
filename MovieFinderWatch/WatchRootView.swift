import SwiftUI

struct WatchRootView: View {
    var body: some View {
        TabView {
            WatchFeedView(category: .trending)
            WatchFeedView(category: .topRated)
            WatchFavoritesView()
            WatchSearchView()
        }
        .tabViewStyle(.verticalPage)
    }
}

struct WatchFeedView: View {
    let category: MovieCategory

    @Environment(CatalogStore.self) private var catalog
    @State private var path: [Movie] = []

    var body: some View {
        let feed = catalog.feed(for: category)

        NavigationStack(path: $path) {
            Group {
                if case .failed(let error) = feed.phase {
                    WatchMessageView(title: error.title, message: error.message, systemImage: error.systemImage)
                } else if feed.movies.isEmpty {
                    ProgressView()
                } else {
                    List(feed.movies) { movie in
                        NavigationLink(value: movie) {
                            WatchMovieRow(movie: movie)
                        }
                        .task {
                            await feed.loadMore(after: movie)
                        }
                    }
                }
            }
            .navigationTitle(Text(category.title))
            .navigationDestination(for: Movie.self) { movie in
                WatchDetailView(movie: movie)
            }
        }
        .task {
            await feed.loadIfNeeded()
            #if DEBUG
            if category == .trending, ProcessInfo.processInfo.arguments.contains("-open-first-movie"), let first = feed.movies.first {
                path = [first]
            }
            #endif
        }
    }
}

struct WatchFavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        NavigationStack {
            Group {
                if favorites.movies.isEmpty {
                    WatchMessageView(
                        title: "No Favorites",
                        message: "Tap the heart on a movie to save it.",
                        systemImage: "heart"
                    )
                } else {
                    List(favorites.movies) { movie in
                        NavigationLink(value: movie) {
                            WatchMovieRow(movie: movie)
                        }
                    }
                }
            }
            .navigationTitle("Favorites")
            .navigationDestination(for: Movie.self) { movie in
                WatchDetailView(movie: movie)
            }
        }
    }
}

struct WatchMovieRow: View {
    let movie: Movie

    var body: some View {
        HStack(spacing: 10) {
            PosterView(movie: movie, size: .thumbnail, cornerRadius: 6)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(movie.title)
                    .font(.headline)
                    .lineLimit(2)
                if movie.hasRating {
                    RatingLabel(rating: movie.voteAverage)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

struct WatchMessageView: View {
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    let systemImage: String

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
        }
    }
}

#Preview(traits: .mockData) {
    WatchRootView()
}
