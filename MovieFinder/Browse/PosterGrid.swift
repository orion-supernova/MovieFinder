import SwiftUI
import TipKit

struct PosterGrid: View {
    let movies: [Movie]
    var onAppear: ((Movie) -> Void)?
    var showsFavoriteTip = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    static func columns(for dynamicTypeSize: DynamicTypeSize) -> [GridItem] {
        let scale: CGFloat = dynamicTypeSize.isAccessibilitySize ? 1.6 : 1
        #if os(macOS)
        return [GridItem(.adaptive(minimum: 150 * scale, maximum: 210 * scale), spacing: 20, alignment: .top)]
        #elseif os(visionOS)
        return [GridItem(.adaptive(minimum: 180 * scale, maximum: 240 * scale), spacing: 24, alignment: .top)]
        #else
        return [GridItem(.adaptive(minimum: 104 * scale, maximum: 190 * scale), spacing: 14, alignment: .top)]
        #endif
    }

    var body: some View {
        LazyVGrid(columns: Self.columns(for: dynamicTypeSize), spacing: 24) {
            ForEach(movies) { movie in
                NavigationLink(value: movie) {
                    PosterCard(movie: movie)
                }
                .buttonStyle(.plain)
                .movieTransitionSource(movie)
                .contextMenu {
                    FavoriteButton(movie: movie)
                }
                .favoriteAccessibilityAction(movie)
                .popoverTip(showsFavoriteTip && movie.id == movies.first?.id ? FavoriteHoldTip() : nil, arrowEdge: .top)
                .tipHint(showsFavoriteTip && movie.id == movies.first?.id ? FavoriteHoldTip() : nil, style: .press)
                .onAppear {
                    onAppear?(movie)
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

struct PosterCard: View {
    let movie: Movie

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            PosterView(movie: movie)
                .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                #if os(iOS) || os(visionOS)
                .hoverEffect(.highlight)
                #endif

            VStack(alignment: .leading, spacing: 2) {
                Text(movie.title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2, reservesSpace: true)

                HStack(spacing: 6) {
                    if let year = movie.releaseYear {
                        Text(year, format: .number.grouping(.never))
                    }
                    if movie.hasRating {
                        RatingLabel(rating: movie.voteAverage)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(movie.title)
        .accessibilityValue(movie.accessibilitySummary)
        .accessibilityIdentifier("poster.\(movie.id)")
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        ScrollView {
            PosterGrid(movies: SampleData.movies)
        }
    }
}
