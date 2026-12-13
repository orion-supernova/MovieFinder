import SwiftUI

struct PosterGrid: View {
    let movies: [Movie]
    var onAppear: ((Movie) -> Void)?

    static var columns: [GridItem] {
        #if os(macOS)
        [GridItem(.adaptive(minimum: 150, maximum: 210), spacing: 20, alignment: .top)]
        #elseif os(visionOS)
        [GridItem(.adaptive(minimum: 180, maximum: 240), spacing: 24, alignment: .top)]
        #else
        [GridItem(.adaptive(minimum: 104, maximum: 190), spacing: 14, alignment: .top)]
        #endif
    }

    var body: some View {
        LazyVGrid(columns: Self.columns, spacing: 24) {
            ForEach(movies) { movie in
                NavigationLink(value: movie) {
                    PosterCard(movie: movie)
                }
                .buttonStyle(.plain)
                .movieTransitionSource(movie)
                .contextMenu {
                    FavoriteButton(movie: movie)
                }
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
                    .lineLimit(1)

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
            }
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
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
