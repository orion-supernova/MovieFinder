import SwiftUI
import TipKit

struct HeroCarousel: View {
    let movies: [Movie]

    private let spacing: CGFloat = 16

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: spacing) {
                ForEach(movies) { movie in
                    NavigationLink(value: movie) {
                        HeroCard(movie: movie)
                    }
                    .popoverTip(movie.id == movies.first?.id ? swipeTip : nil, arrowEdge: .bottom)
                    .buttonStyle(.plain)
                    .movieTransitionSource(movie)
                    .contextMenu {
                        FavoriteButton(movie: movie)
                    }
                    .favoriteAccessibilityAction(movie)
                    .containerRelativeFrame(.horizontal) { length, _ in
                        length > 700 ? (length - spacing) / 2 : length
                    }
                    #if os(iOS) || os(visionOS)
                    .hoverEffect(.lift)
                    #endif
                }
            }
            .scrollTargetLayout()
            .tipHint(movies.isEmpty ? nil : swipeTip, style: .swipe)
        }
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .onScrollPhaseChange { _, phase in
            if phase == .interacting {
                swipeTip.invalidate(reason: .actionPerformed)
            }
        }
    }

    private var swipeTip: HeroSwipeTip { HeroSwipeTip() }
}

struct HeroCard: View {
    let movie: Movie

    var body: some View {
        BackdropView(movie: movie)
            .aspectRatio(16 / 10, contentMode: .fit)
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.45),
                        .init(color: .black.opacity(0.75), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(movie.title)
                        .font(.title2.bold())
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        if let year = movie.releaseYear {
                            Text(year, format: .number.grouping(.never))
                        }
                        if movie.hasRating {
                            RatingLabel(rating: movie.voteAverage)
                        }
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.4), radius: 4)
                .padding(20)
            }
            .clipShape(.rect(cornerRadius: 24))
            .contentShape(.rect(cornerRadius: 24))
            .shadow(color: .black.opacity(0.15), radius: 16, y: 8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(movie.title)
            .accessibilityValue(movie.accessibilitySummary)
            .accessibilityHint("Shows movie details")
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        HeroCarousel(movies: Array(SampleData.movies.prefix(5)))
    }
}
