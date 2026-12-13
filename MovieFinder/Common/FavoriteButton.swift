import SwiftUI

struct FavoriteButton: View {
    let movie: Movie

    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        let isFavorite = favorites.isFavorite(movie.id)

        Button {
            withAnimation(.snappy) {
                favorites.toggle(movie)
            }
        } label: {
            Label(
                isFavorite ? "Remove from Favorites" : "Add to Favorites",
                systemImage: isFavorite ? "heart.fill" : "heart"
            )
            .contentTransition(.symbolEffect(.replace))
        }
        .symbolEffect(.bounce, value: isFavorite)
        .sensoryFeedback(isFavorite ? .success : .selection, trigger: isFavorite)
        .accessibilityIdentifier("favoriteButton")
        .accessibilityValue(isFavorite ? Text("Favorite") : Text("Not favorite"))
    }
}

#Preview(traits: .mockData) {
    FavoriteButton(movie: SampleData.movies[6])
        .buttonStyle(.borderedProminent)
        .padding()
}
