import SwiftUI

struct PosterView: View {
    let movie: Movie
    var size: TMDBImage.Size = .poster
    var cornerRadius: CGFloat = 12

    var body: some View {
        RemoteImage(url: TMDBImage.url(for: movie.posterPath, size: size), maxPixelSize: size == .thumbnail ? 300 : 700) {
            ArtworkPlaceholder(title: movie.title, seed: movie.id)
        }
        .aspectRatio(2 / 3, contentMode: .fit)
        .clipShape(.rect(cornerRadius: cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(.primary.opacity(0.08), lineWidth: 0.5)
        }
        .accessibilityHidden(true)
    }
}

struct BackdropView: View {
    let movie: Movie

    var body: some View {
        RemoteImage(url: TMDBImage.url(for: movie.backdropPath ?? movie.posterPath, size: .backdrop), maxPixelSize: 1600) {
            ArtworkPlaceholder(title: nil, seed: movie.id)
        }
        .accessibilityHidden(true)
    }
}

struct ArtworkPlaceholder: View {
    let title: String?
    let seed: Int

    var body: some View {
        Rectangle()
            .fill(gradient)
            .overlay {
                if title != nil {
                    LinearGradient(colors: [.black.opacity(0.35), .black.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if let title {
                    Text(title)
                        .font(.headline)
                        .fontDesign(.serif)
                        .foregroundStyle(.white)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)
                        .padding(12)
                }
            }
            .overlay {
                if title == nil {
                    Image(systemName: "film")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.35))
                }
            }
    }

    private var gradient: LinearGradient {
        let palettes: [[Color]] = [
            [.indigo, .purple],
            [.teal, .blue],
            [.orange, .pink],
            [.mint, .teal],
            [.pink, .purple],
            [.blue, .indigo],
            [.brown, .orange],
            [.cyan, .indigo],
        ]
        let colors = palettes[abs(seed) % palettes.count]
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    HStack {
        PosterView(movie: SampleData.movies[0])
        PosterView(movie: SampleData.movies[1])
    }
    .frame(width: 320)
    .padding()
}
