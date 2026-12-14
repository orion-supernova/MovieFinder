import SwiftUI
import TipKit

struct MovieDetailView: View {
    let movie: Movie

    @Environment(MovieDetailStore.self) private var store
    @State private var showsNavigationTitle = false

    var body: some View {
        let state = store.state(for: movie.id)
        let detail = state.value

        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                DetailHeader(movie: detail?.movie ?? movie, detail: detail)

                VStack(alignment: .leading, spacing: 32) {
                    DetailActions(movie: detail?.movie ?? movie, trailer: detail?.trailer)

                    if !movie.overview.isEmpty || detail?.overview.isEmpty == false {
                        Text(detail?.overview ?? movie.overview)
                            .font(.body)
                            .foregroundStyle(.primary.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    switch state {
                    case .loaded(let detail):
                        DetailFacts(detail: detail)
                        if !detail.cast.isEmpty {
                            CastRow(cast: detail.cast)
                        }
                        if !detail.similar.isEmpty {
                            SimilarRow(movies: detail.similar)
                        }
                    case .failed(let error):
                        ErrorStateView(error: error) {
                            await store.reload(movie.id)
                        }
                    case .idle, .loading:
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 24)
                    }
                }
                .padding(20)
                .frame(maxWidth: 900, alignment: .leading)
            }
        }
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top > 320
        } action: { _, isPastHeader in
            withAnimation(.easeInOut(duration: 0.2)) {
                showsNavigationTitle = isPastHeader
            }
        }
        .ignoresSafeArea(edges: .top)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #elseif os(macOS)
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        #endif
        .navigationTitle(showsNavigationTitle ? movie.title : "")
        .toolbar {
            if showsNavigationTitle {
                ToolbarItem(placement: .primaryAction) {
                    FavoriteButton(movie: detail?.movie ?? movie)
                        .tint(.pink)
                }
            }
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: URL(string: "https://www.themoviedb.org/movie/\(movie.id)")!) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
        .task(id: movie.id) {
            OpenMovieTip().invalidate(reason: .actionPerformed)
            await MovieTips.movieOpened.donate()
            await store.load(movie.id)
        }
    }
}

private struct DetailHeader: View {
    let movie: Movie
    let detail: MovieDetail?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var width: CGFloat = 0

    var body: some View {
        let height = headerHeight
        let isStretchy = !reduceMotion

        BackdropView(movie: movie)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .clipped()
            .visualEffect { content, proxy in
                let offset = isStretchy ? proxy.frame(in: .scrollView).minY : 0
                return content
                    .scaleEffect(offset > 0 ? 1 + offset / height : 1, anchor: .bottom)
                    .offset(y: offset > 0 ? 0 : -offset / 3)
            }
            .clipShape(OpenTopRectangle())
            .backgroundExtensionEffect()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.25),
                        .init(color: .black.opacity(0.65), location: 0.6),
                        .init(color: .black.opacity(0.9), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .overlay(alignment: .bottomLeading) {
                HStack(alignment: .bottom, spacing: 16) {
                    if !dynamicTypeSize.isAccessibilitySize {
                        PosterView(movie: movie, size: .thumbnail, cornerRadius: 10)
                            .frame(width: 96)
                            .shadow(color: .black.opacity(0.4), radius: 12, y: 6)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(movie.title)
                            .font(.largeTitle.bold())
                            .lineLimit(3)
                            .minimumScaleFactor(0.7)

                        if let tagline = detail?.tagline, !tagline.isEmpty {
                            Text(tagline)
                                .font(.subheadline)
                                .italic()
                                .foregroundStyle(.white.opacity(0.92))
                                .lineLimit(2)
                        }

                        MetadataLine(movie: movie, detail: detail)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.92))
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                }
                .foregroundStyle(.white)
                .padding(20)
                .frame(maxWidth: 900, alignment: .leading)
            }
    }

    private var headerHeight: CGFloat {
        #if os(macOS)
        let base = max(420, width * 9 / 16)
        #else
        let base: CGFloat = 460
        #endif
        return dynamicTypeSize.isAccessibilitySize ? base * 1.4 : base
    }
}

private struct MetadataLine: View {
    let movie: Movie
    let detail: MovieDetail?

    var body: some View {
        Text(line)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(accessibilityText)
    }

    private var line: AttributedString {
        var parts: [AttributedString] = []
        if let year = movie.releaseYear {
            parts.append(AttributedString(year.formatted(.number.grouping(.never))))
        }
        if let runtime = detail?.runtime {
            parts.append(AttributedString(Duration.seconds(runtime * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))))
        }
        if movie.hasRating {
            var star = AttributedString("★ ")
            star.foregroundColor = .yellow
            parts.append(star + AttributedString(movie.voteAverage.formatted(.number.precision(.fractionLength(1)))))
        }
        return parts.enumerated().reduce(into: AttributedString()) { line, part in
            if part.offset > 0 {
                line += AttributedString("  ·  ")
            }
            line += part.element
        }
    }

    private var accessibilityText: String {
        var parts: [String] = []
        if let year = movie.releaseYear {
            parts.append(year.formatted(.number.grouping(.never)))
        }
        if let runtime = detail?.runtime {
            parts.append(Duration.seconds(runtime * 60).formatted(.units(allowed: [.hours, .minutes], width: .wide)))
        }
        if movie.hasRating {
            parts.append(String(localized: "Rated \(movie.voteAverage, format: .number.precision(.fractionLength(1))) out of 10"))
        }
        return parts.formatted(.list(type: .and, width: .narrow))
    }
}

nonisolated private struct OpenTopRectangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path(CGRect(x: rect.minX, y: rect.minY - 10_000, width: rect.width, height: rect.height + 10_000))
    }
}

private struct DetailActions: View {
    let movie: Movie
    let trailer: Video?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        GlassGroup {
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
                : AnyLayout(HStackLayout(spacing: 12))

            layout {
                FavoriteButton(movie: movie, isCompact: true)
                    .glassProminentButtonStyle()
                    .tint(favorites.isFavorite(movie.id) ? .pink : .accentColor)
                    .controlSize(.large)

                if let url = trailer?.url {
                    Link(destination: url) {
                        Label("Trailer", systemImage: "play.fill")
                    }
                    .glassButtonStyle()
                    .controlSize(.large)
                }
            }
        }
    }
}

private struct DetailFacts: View {
    let detail: MovieDetail

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !detail.genres.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(detail.genres) { genre in
                            Text(genre.name)
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(.fill.tertiary, in: .capsule)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }

            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 12) {
                    released
                    runtime
                    rating
                    votes
                }
            } else {
                Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 12) {
                    GridRow {
                        released
                        runtime
                    }
                    GridRow {
                        rating
                        votes
                    }
                }
            }
        }
    }

    private var released: some View {
        fact("Released", value: detail.releaseDate.map { $0.formatted(date: .long, time: .omitted) })
    }

    private var runtime: some View {
        fact("Runtime", value: detail.runtime.map {
            Duration.seconds($0 * 60).formatted(.units(allowed: [.hours, .minutes], width: .wide))
        })
    }

    private var rating: some View {
        fact("Rating", value: detail.voteCount > 0
            ? String(localized: "\(detail.voteAverage, format: .number.precision(.fractionLength(1))) / 10")
            : nil)
    }

    private var votes: some View {
        fact("Votes", value: detail.voteCount > 0 ? detail.voteCount.formatted() : nil)
    }

    private func fact(_ title: LocalizedStringKey, value: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Text(value ?? String(localized: "Unknown"))
                .font(.subheadline.weight(.medium))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        MovieDetailView(movie: SampleData.movies[0])
    }
}
