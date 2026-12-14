import SwiftUI
import TipKit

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

    @State private var tips = TipGroup(.ordered) {
        HeroSwipeTip()
        ScrollTip()
        OpenMovieTip()
        FavoriteHoldTip()
    }

    private let heroCount = 5

    private var currentTip: (any AnimatedTip)? {
        tips.currentTip as? any AnimatedTip
    }

    private func arrowEdge(for tip: any AnimatedTip) -> Edge? {
        switch tip.motion {
        case .swipe: .top
        case .scroll: .bottom
        case .tap, .hold: nil
        }
    }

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
                            HeroCarousel(movies: Array(feed.movies.prefix(heroCount)), tip: currentTip as? HeroSwipeTip)

                            if let currentTip {
                                TipView(currentTip, arrowEdge: arrowEdge(for: currentTip))
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, -12)
                                    .id(currentTip.id)
                            }

                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader(feed.category.subtitle)
                                    .padding(.horizontal, 20)

                                PosterGrid(movies: Array(feed.movies.dropFirst(heroCount)), onAppear: { movie in
                                    Task { await feed.loadMore(after: movie) }
                                }, posterTip: currentTip)
                            }
                            .tipHint(currentTip as? ScrollTip)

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
                .onScrollGeometryChange(for: Bool.self) { geometry in
                    geometry.contentOffset.y + geometry.contentInsets.top > 160
                } action: { _, scrolledDown in
                    if scrolledDown {
                        ScrollTip().invalidate(reason: .actionPerformed)
                    }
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
