import SwiftUI

struct CastRow: View {
    let cast: [CastMember]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cast")
                .font(.title3.bold())

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 16) {
                    ForEach(cast.prefix(20)) { member in
                        CastCard(member: member)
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

    var body: some View {
        VStack(spacing: 8) {
            RemoteImage(url: TMDBImage.url(for: member.profilePath, size: .profile), maxPixelSize: 240) {
                Circle()
                    .fill(.fill.tertiary)
                    .overlay {
                        Text(member.name.initials)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
            }
            .frame(width: 80, height: 80)
            .clipShape(.circle)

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
        .frame(width: 92)
        .accessibilityElement(children: .combine)
    }
}

struct SimilarRow: View {
    let movies: [Movie]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("More Like This")
                .font(.title3.bold())

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 14) {
                    ForEach(movies.prefix(15)) { movie in
                        NavigationLink(value: movie) {
                            PosterCard(movie: movie)
                                .frame(width: 120)
                        }
                        .buttonStyle(.plain)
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
