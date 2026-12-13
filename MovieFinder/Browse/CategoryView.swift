import SwiftUI

struct CategoryView: View {
    let category: MovieCategory

    @Environment(CatalogStore.self) private var catalog

    var body: some View {
        NavigationStack {
            FeedView(feed: catalog.feed(for: category))
                .navigationTitle(Text(category.title))
                .movieDestinations()
                .settingsToolbarButton()
        }
    }
}

struct FeedView: View {
    let feed: MovieFeed

    private let heroCount = 5

    var body: some View {
        Group {
            if case .failed(let error) = feed.phase {
                ErrorStateView(error: error) {
                    await feed.refresh()
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 32) {
                        if feed.movies.isEmpty {
                            FeedPlaceholder()
                        } else {
                            HeroCarousel(movies: Array(feed.movies.prefix(heroCount)))

                            VStack(alignment: .leading, spacing: 12) {
                                Text(feed.category.subtitle)
                                    .font(.title3.bold())
                                    .padding(.horizontal, 20)

                                PosterGrid(movies: Array(feed.movies.dropFirst(heroCount))) { movie in
                                    Task { await feed.loadMore(after: movie) }
                                }
                            }

                            if feed.isLoadingMore {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .padding(.vertical)
                }
                .refreshable {
                    await feed.refresh()
                }
            }
        }
        .task {
            await feed.loadIfNeeded()
        }
        .focusedSceneValue(\.refreshFeed, feed)
        .accessibilityIdentifier("feed.\(feed.category.rawValue)")
    }
}

private struct FeedPlaceholder: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            RoundedRectangle(cornerRadius: 24)
                .fill(.quaternary)
                .aspectRatio(16 / 9, contentMode: .fit)
                .frame(maxWidth: 720)
                .padding(.horizontal, 20)

            LazyVGrid(columns: PosterGrid.columns, spacing: 24) {
                ForEach(0..<12, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.quaternary)
                        .aspectRatio(2 / 3, contentMode: .fit)
                }
            }
            .padding(.horizontal, 20)
        }
        .accessibilityLabel("Loading")
    }
}

#Preview(traits: .mockData) {
    CategoryView(category: .trending)
}
