import SwiftUI

struct SearchView: View {
    @Environment(SearchStore.self) private var search

    var body: some View {
        @Bindable var search = search

        NavigationStack {
            content
                .navigationTitle("Search")
                .movieDestinations()
        }
        .searchable(text: $search.query, prompt: "Movies")
    }

    @ViewBuilder
    private var content: some View {
        switch search.state {
        case .idle:
            ContentUnavailableView {
                Label("Find a Movie", systemImage: "popcorn")
            } description: {
                Text("Search across millions of movies on TMDB.")
            }
        case .searching:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .results(let movies):
            List(movies) { movie in
                NavigationLink(value: movie) {
                    SearchResultRow(movie: movie)
                }
                .movieTransitionSource(movie)
                .contextMenu {
                    FavoriteButton(movie: movie)
                }
                .favoriteAccessibilityAction(movie)
            }
            .listStyle(.plain)
            .accessibilityIdentifier("searchResults")
        case .empty:
            ContentUnavailableView.search(text: search.submittedQuery)
        case .failed(let error):
            ErrorStateView(error: error) {
                search.retry()
            }
        }
    }
}

private struct SearchResultRow: View {
    let movie: Movie

    var body: some View {
        HStack(spacing: 14) {
            PosterView(movie: movie, size: .thumbnail, cornerRadius: 8)
                .frame(width: 56)

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.headline)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    if let year = movie.releaseYear {
                        Text(year, format: .number.grouping(.never))
                    }
                    if movie.hasRating {
                        RatingLabel(rating: movie.voteAverage)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                if !movie.overview.isEmpty {
                    Text(movie.overview)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(movie.title)
        .accessibilityValue(movie.accessibilitySummary)
        .accessibilityIdentifier("searchResult.\(movie.id)")
    }
}

#Preview(traits: .mockData) {
    SearchView()
}
