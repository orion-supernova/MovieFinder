import SwiftUI

struct CategoryView: View {
    let category: MovieCategory

    @Environment(CatalogStore.self) private var catalog
    @State private var path = NavigationPath()

    var body: some View {
        let feed = catalog.feed(for: category)

        NavigationStack(path: $path) {
            FeedView(feed: feed)
                .navigationTitle(Text(category.title))
                .hidesToolbarTitleOnMac()
                .movieDestinations()
                .settingsToolbarButton()
        }
        #if DEBUG
        .onChange(of: feed.movies.first) { _, first in
            if category == .trending, path.isEmpty, let first, ProcessInfo.processInfo.arguments.contains("-open-first-movie") {
                path.append(first)
            }
        }
        #endif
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
                        #if os(macOS)
                        PageTitle(feed.category.title)
                            .padding(.horizontal, 20)
                            .padding(.bottom, -8)
                        #endif

                        if feed.movies.isEmpty {
                            FeedPlaceholder()
                        } else {
                            HeroCarousel(movies: Array(feed.movies.prefix(heroCount)))

                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader(feed.category.subtitle)
                                    .padding(.horizontal, 20)

                                PosterGrid(movies: Array(feed.movies.dropFirst(heroCount)), onAppear: { movie in
                                    Task { await feed.loadMore(after: movie) }
                                }, showsFavoriteTip: true)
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
        .task(id: feed.generation) {
            await feed.loadIfNeeded()
        }
        .focusedSceneValue(\.refreshFeed, feed)
        .accessibilityIdentifier("feed.\(feed.category.rawValue)")
    }
}

private struct FeedPlaceholder: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            RoundedRectangle(cornerRadius: 24)
                .fill(.quaternary)
                .aspectRatio(16 / 9, contentMode: .fit)
                .frame(maxWidth: 720)
                .padding(.horizontal, 20)

            LazyVGrid(columns: PosterGrid.columns(for: dynamicTypeSize), spacing: 24) {
                ForEach(0..<12, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.quaternary)
                        .aspectRatio(2 / 3, contentMode: .fit)
                }
            }
            .padding(.horizontal, 20)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading movies")
    }
}

#Preview(traits: .mockData) {
    CategoryView(category: .trending)
}
