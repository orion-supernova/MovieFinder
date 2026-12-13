import Foundation

nonisolated struct MovieDetail: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let title: String
    let tagline: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: Date?
    let runtime: Int?
    let voteAverage: Double
    let voteCount: Int
    let genres: [Genre]
    let cast: [CastMember]
    let videos: [Video]
    let similar: [Movie]

    init(
        id: Int,
        title: String,
        tagline: String = "",
        overview: String = "",
        posterPath: String? = nil,
        backdropPath: String? = nil,
        releaseDate: Date? = nil,
        runtime: Int? = nil,
        voteAverage: Double = 0,
        voteCount: Int = 0,
        genres: [Genre] = [],
        cast: [CastMember] = [],
        videos: [Video] = [],
        similar: [Movie] = []
    ) {
        self.id = id
        self.title = title
        self.tagline = tagline
        self.overview = overview
        self.posterPath = posterPath
        self.backdropPath = backdropPath
        self.releaseDate = releaseDate
        self.runtime = runtime
        self.voteAverage = voteAverage
        self.voteCount = voteCount
        self.genres = genres
        self.cast = cast
        self.videos = videos
        self.similar = similar
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case tagline
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case runtime
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genres
        case credits
        case videos
        case similar
    }

    private struct Credits: Decodable {
        let cast: [CastMember]
    }

    private struct Results<Element: Decodable>: Decodable {
        let results: [Element]
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        tagline = try container.decodeIfPresent(String.self, forKey: .tagline) ?? ""
        overview = try container.decodeIfPresent(String.self, forKey: .overview) ?? ""
        posterPath = try container.decodeIfPresent(String.self, forKey: .posterPath)
        backdropPath = try container.decodeIfPresent(String.self, forKey: .backdropPath)
        releaseDate = try container.decodeTMDBDate(forKey: .releaseDate)
        runtime = try container.decodeIfPresent(Int.self, forKey: .runtime).flatMap { $0 > 0 ? $0 : nil }
        voteAverage = try container.decodeIfPresent(Double.self, forKey: .voteAverage) ?? 0
        voteCount = try container.decodeIfPresent(Int.self, forKey: .voteCount) ?? 0
        genres = try container.decodeIfPresent([Genre].self, forKey: .genres) ?? []
        cast = try container.decodeIfPresent(Credits.self, forKey: .credits)?.cast ?? []
        videos = try container.decodeIfPresent(Results<Video>.self, forKey: .videos)?.results ?? []
        similar = try container.decodeIfPresent(Results<Movie>.self, forKey: .similar)?.results ?? []
    }
}

nonisolated extension MovieDetail {
    var movie: Movie {
        Movie(
            id: id,
            title: title,
            overview: overview,
            posterPath: posterPath,
            backdropPath: backdropPath,
            releaseDate: releaseDate,
            voteAverage: voteAverage,
            voteCount: voteCount,
            genreIDs: genres.map(\.id)
        )
    }

    var trailer: Video? {
        let youTube = videos.filter { $0.site == "YouTube" }
        return youTube.first { $0.type == "Trailer" && $0.isOfficial }
            ?? youTube.first { $0.type == "Trailer" }
            ?? youTube.first { $0.type == "Teaser" }
    }

    var releaseYear: Int? {
        movie.releaseYear
    }
}

nonisolated struct Genre: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
}

nonisolated struct CastMember: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
    let character: String
    let profilePath: String?

    init(id: Int, name: String, character: String, profilePath: String? = nil) {
        self.id = id
        self.name = name
        self.character = character
        self.profilePath = profilePath
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case character
        case profilePath = "profile_path"
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        character = try container.decodeIfPresent(String.self, forKey: .character) ?? ""
        profilePath = try container.decodeIfPresent(String.self, forKey: .profilePath)
    }
}

nonisolated struct Video: Decodable, Hashable, Identifiable, Sendable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let isOfficial: Bool

    init(id: String, key: String, name: String, site: String = "YouTube", type: String = "Trailer", isOfficial: Bool = true) {
        self.id = id
        self.key = key
        self.name = name
        self.site = site
        self.type = type
        self.isOfficial = isOfficial
    }

    enum CodingKeys: String, CodingKey {
        case id
        case key
        case name
        case site
        case type
        case isOfficial = "official"
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        key = try container.decode(String.self, forKey: .key)
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        site = try container.decodeIfPresent(String.self, forKey: .site) ?? ""
        type = try container.decodeIfPresent(String.self, forKey: .type) ?? ""
        isOfficial = try container.decodeIfPresent(Bool.self, forKey: .isOfficial) ?? false
    }

    var url: URL? {
        guard site == "YouTube" else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }
}
