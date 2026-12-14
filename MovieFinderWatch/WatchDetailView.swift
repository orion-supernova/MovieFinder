import SwiftUI

struct WatchDetailView: View {
    let movie: Movie

    @Environment(MovieDetailStore.self) private var store
    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        let detail = store.state(for: movie.id).value
        let isFavorite = favorites.isFavorite(movie.id)

        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    PosterView(movie: movie, cornerRadius: 8)
                        .frame(width: 64)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(movie.title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .lineLimit(3)
                        Text(facts(runtime: detail?.runtime))
                        if movie.hasRating {
                            RatingLabel(rating: movie.voteAverage)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)

                if !movie.overview.isEmpty {
                    Text(detail?.overview ?? movie.overview)
                        .font(.footnote)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    favorites.toggle(detail?.movie ?? movie)
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: isFavorite)
                }
                .tint(.pink)
                .accessibilityLabel(isFavorite ? Text("Remove from Favorites") : Text("Add to Favorites"))
                .sensoryFeedback(.success, trigger: isFavorite)
            }
        }
        .task {
            await store.load(movie.id)
        }
    }

    private func facts(runtime: Int?) -> String {
        var parts: [String] = []
        if let year = movie.releaseYear {
            parts.append(year.formatted(.number.grouping(.never)))
        }
        if let runtime {
            parts.append(Duration.seconds(runtime * 60).formatted(.units(allowed: [.hours, .minutes], width: .narrow)))
        }
        return parts.joined(separator: " · ")
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        WatchDetailView(movie: SampleData.movies[0])
    }
}
