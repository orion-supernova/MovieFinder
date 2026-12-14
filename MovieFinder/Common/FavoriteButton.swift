import SwiftUI
import TipKit

struct FavoriteButton: View {
    let movie: Movie
    var isCompact = false

    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        let isFavorite = favorites.isFavorite(movie.id)

        Button {
            withAnimation(.snappy) {
                favorites.toggle(movie)
            }
            FavoriteHoldTip().invalidate(reason: .actionPerformed)
        } label: {
            Label(title(isFavorite: isFavorite), systemImage: isFavorite ? "heart.fill" : "heart")
                .contentTransition(.symbolEffect(.replace))
        }
        .symbolEffect(.bounce, value: isFavorite)
        .sensoryFeedback(isFavorite ? .success : .selection, trigger: isFavorite)
        .accessibilityIdentifier("favoriteButton")
        .accessibilityLabel(isFavorite ? Text("Remove from Favorites") : Text("Add to Favorites"))
    }

    private func title(isFavorite: Bool) -> LocalizedStringKey {
        switch (isCompact, isFavorite) {
        case (true, true): "Favorited"
        case (true, false): "Favorite"
        case (false, true): "Remove from Favorites"
        case (false, false): "Add to Favorites"
        }
    }
}

struct FavoriteAccessibilityAction: ViewModifier {
    let movie: Movie

    @Environment(FavoritesStore.self) private var favorites

    func body(content: Content) -> some View {
        content.accessibilityAction(
            named: favorites.isFavorite(movie.id) ? Text("Remove from Favorites") : Text("Add to Favorites")
        ) {
            favorites.toggle(movie)
        }
    }
}

extension View {
    func favoriteAccessibilityAction(_ movie: Movie) -> some View {
        modifier(FavoriteAccessibilityAction(movie: movie))
    }
}

#Preview(traits: .mockData) {
    VStack(spacing: 16) {
        FavoriteButton(movie: SampleData.movies[6], isCompact: true)
            .glassProminentButtonStyle()
            .controlSize(.large)
        FavoriteButton(movie: SampleData.movies[6])
    }
    .padding()
}
