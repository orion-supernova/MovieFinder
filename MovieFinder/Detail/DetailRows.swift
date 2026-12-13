import SwiftUI
import TipKit

struct CastRow: View {
    let cast: [CastMember]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Cast")
                .popoverTip(CastTip(), arrowEdge: .bottom)

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 16) {
                    ForEach(cast.prefix(20)) { member in
                        NavigationLink(value: member) {
                            CastCard(member: member)
                        }
                        .buttonStyle(.plain)
                        #if os(iOS) || os(visionOS)
                        .hoverEffect(.highlight)
                        #endif
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        }
    }
}

private struct CastCard: View {
    let member: CastMember

    @ScaledMetric(relativeTo: .caption) private var width: CGFloat = 92

    var body: some View {
        VStack(spacing: 8) {
            ProfileImage(name: member.name, path: member.profilePath, size: 80)

            VStack(spacing: 2) {
                Text(member.name)
                    .font(.caption.weight(.semibold))
                Text(member.character)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .lineLimit(2)
            .multilineTextAlignment(.center)
        }
        .frame(width: width)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows movies with \(member.name)")
        .accessibilityIdentifier("cast.\(member.id)")
    }
}

struct SimilarRow: View {
    let movies: [Movie]

    @ScaledMetric(relativeTo: .subheadline) private var cardWidth: CGFloat = 120

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("More Like This")

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 14) {
                    ForEach(movies.prefix(15)) { movie in
                        NavigationLink(value: movie) {
                            PosterCard(movie: movie)
                                .frame(width: cardWidth)
                        }
                        .buttonStyle(.plain)
                        .movieTransitionSource(movie)
                        .contextMenu {
                            FavoriteButton(movie: movie)
                        }
                        .favoriteAccessibilityAction(movie)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        }
    }
}

extension String {
    var initials: String {
        split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        VStack(spacing: 32) {
            CastRow(cast: SampleData.detail.cast)
            SimilarRow(movies: SampleData.detail.similar)
        }
        .padding()
    }
}
