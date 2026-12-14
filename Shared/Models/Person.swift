import Foundation

nonisolated struct Person: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
    let biography: String
    let birthday: Date?
    let deathday: Date?
    let placeOfBirth: String?
    let profilePath: String?
    let knownForDepartment: String?
    let credits: [PersonCredit]

    init(
        id: Int,
        name: String,
        biography: String = "",
        birthday: Date? = nil,
        deathday: Date? = nil,
        placeOfBirth: String? = nil,
        profilePath: String? = nil,
        knownForDepartment: String? = nil,
        credits: [PersonCredit] = []
    ) {
        self.id = id
        self.name = name
        self.biography = biography
        self.birthday = birthday
        self.deathday = deathday
        self.placeOfBirth = placeOfBirth
        self.profilePath = profilePath
        self.knownForDepartment = knownForDepartment
        self.credits = credits
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case biography
        case birthday
        case deathday
        case placeOfBirth = "place_of_birth"
        case profilePath = "profile_path"
        case knownForDepartment = "known_for_department"
        case movieCredits = "movie_credits"
    }

    private struct MovieCredits: Decodable {
        let cast: [PersonCredit]
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        biography = try container.decodeIfPresent(String.self, forKey: .biography) ?? ""
        birthday = try container.decodeTMDBDate(forKey: .birthday)
        deathday = try container.decodeTMDBDate(forKey: .deathday)
        placeOfBirth = try container.decodeIfPresent(String.self, forKey: .placeOfBirth)
        profilePath = try container.decodeIfPresent(String.self, forKey: .profilePath)
        knownForDepartment = try container.decodeIfPresent(String.self, forKey: .knownForDepartment)
        let cast = try container.decodeIfPresent(MovieCredits.self, forKey: .movieCredits)?.cast ?? []
        credits = cast.uniqued()
    }
}

nonisolated struct PersonCredit: Decodable, Hashable, Identifiable, Sendable {
    let movie: Movie
    let character: String
    let popularity: Double

    var id: Movie.ID { movie.id }

    init(movie: Movie, character: String = "", popularity: Double = 0) {
        self.movie = movie
        self.character = character
        self.popularity = popularity
    }

    enum CodingKeys: String, CodingKey {
        case character
        case popularity
    }

    init(from decoder: any Decoder) throws {
        movie = try Movie(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        character = try container.decodeIfPresent(String.self, forKey: .character) ?? ""
        popularity = try container.decodeIfPresent(Double.self, forKey: .popularity) ?? 0
    }
}

nonisolated extension Person {
    var knownFor: [PersonCredit] {
        Array(credits.filter { $0.movie.posterPath != nil || $0.movie.voteCount > 0 }
            .sorted { $0.popularity > $1.popularity }
            .prefix(10))
    }

    var filmography: [PersonCredit] {
        credits
            .filter { $0.movie.posterPath != nil || $0.movie.voteCount > 0 }
            .sorted { ($0.movie.releaseDate ?? .distantPast) > ($1.movie.releaseDate ?? .distantPast) }
    }

    func age(on date: Date = .now) -> Int? {
        guard let birthday else { return nil }
        return Calendar(identifier: .gregorian).dateComponents([.year], from: birthday, to: deathday ?? date).year
    }
}
