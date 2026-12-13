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
                PosterView(movie: movie, cornerRadius: 10)
                    .frame(maxWidth: 110)
                    .frame(maxWidth: .infinity)

                Text(movie.title)
                    .font(.headline)

                HStack(spacing: 6) {
                    if let year = movie.releaseYear {
                        Text(year, format: .number.grouping(.never))
                    }
                    if let runtime = detail?.runtime {
                        Text(Duration.seconds(runtime * 60), format: .units(allowed: [.hours, .minutes], width: .narrow))
                    }
                    if movie.hasRating {
                        RatingLabel(rating: movie.voteAverage)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Button {
                    favorites.toggle(detail?.movie ?? movie)
                } label: {
                    Label(isFavorite ? "Saved" : "Favorite", systemImage: isFavorite ? "heart.fill" : "heart")
                        .contentTransition(.symbolEffect(.replace))
                }
                .tint(.pink)
                .sensoryFeedback(.success, trigger: isFavorite)

                if !movie.overview.isEmpty {
                    Text(detail?.overview ?? movie.overview)
                        .font(.footnote)
                }
            }
        }
        .navigationTitle(movie.title)
        .task {
            await store.load(movie.id)
        }
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        WatchDetailView(movie: SampleData.movies[0])
    }
}
