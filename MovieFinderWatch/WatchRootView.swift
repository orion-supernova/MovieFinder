import SwiftUI

struct WatchRootView: View {
    @Environment(CatalogStore.self) private var catalog
    @Environment(CloudSyncStore.self) private var cloudSync
    @Environment(\.scenePhase) private var scenePhase
    #if DEBUG
    @Environment(FavoritesStore.self) private var favorites
    #endif
    @State private var page = WatchRootView.initialPage
    @State private var path: [Movie] = []

    var body: some View {
        NavigationStack(path: $path) {
            TabView(selection: $page) {
                WatchFeedView(category: .trending).tag(0)
                WatchFeedView(category: .topRated).tag(1)
                WatchFavoritesView().tag(2)
                WatchSearchView().tag(3)
            }
            .tabViewStyle(.page)
            .navigationDestination(for: Movie.self) { movie in
                WatchDetailView(movie: movie)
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
        #if DEBUG
        .task {
            if ProcessInfo.processInfo.arguments.contains("-showcase") {
                await catalog.feed(for: .trending).loadIfNeeded()
            }
        }
        .onChange(of: catalog.feed(for: .trending).movies.first) { _, first in
            let arguments = ProcessInfo.processInfo.arguments
            if arguments.contains("-showcase"), favorites.movies.isEmpty {
                for movie in catalog.feed(for: .trending).movies.prefix(4) {
                    favorites.toggle(movie)
                }
            }
            if path.isEmpty, let first, arguments.contains("-open-first-movie") {
                path = [first]
            }
        }
        #endif
    }

    private static var initialPage: Int {
        #if DEBUG
        UserDefaults.standard.integer(forKey: "watch-page")
        #else
        0
        #endif
    }
}

struct WatchFeedView: View {
    let category: MovieCategory

    @Environment(CatalogStore.self) private var catalog

    var body: some View {
        let feed = catalog.feed(for: category)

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
        .task {
            await feed.loadIfNeeded()
        }
    }
}

struct WatchFavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites
    @Environment(CloudSyncStore.self) private var sync

    var body: some View {
        Group {
            if favorites.movies.isEmpty {
                WatchMessageView(
                    title: "No Favorites",
                    message: "Tap the heart on a movie to save it.",
                    systemImage: "heart"
                ) {
                    if sync.state.needsAttention {
                        WatchSyncNote(state: sync.state)
                            .padding(.top, 8)
                    }
                }
            } else {
                List {
                    ForEach(favorites.movies) { movie in
                        NavigationLink(value: movie) {
                            WatchMovieRow(movie: movie)
                        }
                    }
                    if sync.state.needsAttention {
                        WatchSyncNote(state: sync.state)
                    }
                }
            }
        }
        .navigationTitle("Favorites")
    }
}

struct WatchSyncNote: View {
    let state: CloudSyncState

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(state.title)
                    .font(.footnote.weight(.semibold))
                if let message = state.message {
                    Text(message)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        } icon: {
            Image(systemName: state.systemImage)
                .foregroundStyle(state.isWarning ? .orange : .secondary)
        }
        .listRowBackground(Color.clear)
        .accessibilityElement(children: .combine)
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

struct WatchMessageView<Footer: View>: View {
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    let systemImage: String
    @ViewBuilder var footer: Footer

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
                footer
                    .multilineTextAlignment(.leading)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
    }
}

extension WatchMessageView where Footer == EmptyView {
    init(title: LocalizedStringResource, message: LocalizedStringResource, systemImage: String) {
        self.init(title: title, message: message, systemImage: systemImage) { EmptyView() }
    }
}

#Preview(traits: .mockData) {
    WatchRootView()
}
