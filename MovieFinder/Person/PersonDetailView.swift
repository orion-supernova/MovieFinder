import SwiftUI
import TipKit

struct PersonDetailView: View {
    let member: CastMember

    @Environment(PersonStore.self) private var store

    var body: some View {
        let state = store.state(for: member.id)

        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                PersonHeader(member: member, person: state.value)

                switch state {
                case .loaded(let person):
                    if !person.biography.isEmpty {
                        Biography(text: person.biography)
                    }
                    if !person.knownFor.isEmpty {
                        KnownForRow(credits: person.knownFor)
                    }
                    if !person.filmography.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader("Filmography")
                                .padding(.horizontal, 20)
                            PosterGrid(movies: person.filmography.map(\.movie))
                        }
                    }
                case .failed(let error):
                    ErrorStateView(error: error) {
                        await store.reload(member.id)
                    }
                case .idle, .loading:
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(member.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task(id: member.id) {
            CastTip().invalidate(reason: .actionPerformed)
            await store.load(member.id)
        }
        .accessibilityIdentifier("person.\(member.id)")
    }
}

private struct PersonHeader: View {
    let member: CastMember
    let person: Person?

    var body: some View {
        VStack(spacing: 14) {
            ProfileImage(name: member.name, path: person?.profilePath ?? member.profilePath, size: 140)
                .shadow(color: .black.opacity(0.2), radius: 16, y: 8)

            VStack(spacing: 6) {
                Text(member.name)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
    }

    private var subtitle: String? {
        guard let person else {
            return member.character.isEmpty ? nil : member.character
        }
        var parts: [String] = []
        if let department = person.knownForDepartment {
            parts.append(department)
        }
        if let birthday = person.birthday {
            let born = birthday.formatted(date: .long, time: .omitted)
            if let age = person.age(), person.deathday == nil {
                parts.append(String(localized: "Born \(born) (age \(age))"))
            } else {
                parts.append(String(localized: "Born \(born)"))
            }
        }
        if let place = person.placeOfBirth {
            parts.append(place)
        }
        return parts.isEmpty ? nil : parts.joined(separator: "\n")
    }
}

private struct Biography: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader("Biography")

            ExpandableText(text: text)
                .foregroundStyle(.primary.opacity(0.9))
        }
        .padding(.horizontal, 20)
    }
}

private struct KnownForRow: View {
    let credits: [PersonCredit]

    @ScaledMetric(relativeTo: .subheadline) private var cardWidth: CGFloat = 120

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Known For")
                .padding(.horizontal, 20)

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 14) {
                    ForEach(credits) { credit in
                        NavigationLink(value: credit.movie) {
                            VStack(alignment: .leading, spacing: 4) {
                                PosterCard(movie: credit.movie)
                                if !credit.character.isEmpty {
                                    Text(credit.character)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            .frame(width: cardWidth)
                        }
                        .buttonStyle(.plain)
                        .movieTransitionSource(credit.movie)
                        .contextMenu {
                            FavoriteButton(movie: credit.movie)
                        }
                        .favoriteAccessibilityAction(credit.movie)
                    }
                }
            }
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .scrollIndicators(.hidden)
        }
    }
}

struct ProfileImage: View {
    let name: String
    let path: String?
    var size: CGFloat = 80

    var body: some View {
        RemoteImage(url: TMDBImage.url(for: path, size: .profile), maxPixelSize: Int(size * 3)) {
            Circle()
                .fill(.fill.tertiary)
                .overlay {
                    Text(name.initials)
                        .font(.system(size: size * 0.32, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .accessibilityHidden(true)
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        PersonDetailView(member: SampleData.detail.cast[0])
            .movieDestinations()
    }
}
