import Foundation

nonisolated enum SampleData {
    static let genres: [Genre] = [
        Genre(id: 18, name: "Drama"),
        Genre(id: 878, name: "Science Fiction"),
        Genre(id: 12, name: "Adventure"),
        Genre(id: 35, name: "Comedy"),
        Genre(id: 53, name: "Thriller"),
        Genre(id: 16, name: "Animation"),
        Genre(id: 10749, name: "Romance"),
        Genre(id: 9648, name: "Mystery"),
    ]

    static let movies: [Movie] = [
        movie(1, "The Quiet Orbit", "A lone engineer aboard a failing station discovers the signal she has been chasing is coming from home.", "2025-03-14", 8.4, [878, 18]),
        movie(2, "Paper Lanterns", "Two estranged sisters reunite to run their late grandmother's night market stall for one final summer.", "2024-07-19", 7.9, [18, 10749]),
        movie(3, "Northbound", "A cartographer and a runaway cross a frozen continent with a map that redraws itself every night.", "2025-11-02", 8.1, [12, 18]),
        movie(4, "Small Hours", "An insomniac radio host starts receiving calls that predict the next day's headlines.", "2023-10-27", 7.6, [53, 9648]),
        movie(5, "Glasshouse", "A botanist inherits a greenhouse where every plant remembers the people who once tended it.", "2024-04-05", 7.2, [16, 18]),
        movie(6, "Second Serve", "A retired tennis champion coaches the clumsiest teenager in town for an unlikely comeback.", "2025-06-20", 6.9, [35, 18]),
        movie(7, "Undertow", "A coastal town's lifeguard uncovers a decades-old secret when the tide refuses to come back in.", "2024-09-13", 7.4, [53, 9648]),
        movie(8, "Atlas of Us", "Over twelve years and six cities, two architects keep almost falling in love.", "2023-02-10", 8.0, [10749, 18]),
        movie(9, "Moth & Lamp", "A shy inventor builds a mechanical moth to deliver letters to the girl across the canal.", "2025-12-05", 8.6, [16, 10749]),
        movie(10, "Static Bloom", "When every screen on Earth goes dark, a florist becomes the most connected person alive.", "2025-08-08", 7.1, [878, 35]),
        movie(11, "The Long Table", "Three generations, one Thanksgiving, and a family recipe nobody can agree on.", "2022-11-23", 7.7, [35, 18]),
        movie(12, "Halfway Light", "Stranded between two time zones, a pilot must land a plane that technically never took off.", "2024-01-26", 7.8, [878, 53]),
        movie(13, "Fieldnotes", "A wildlife documentarian realises the wolves she is filming have been studying her back.", "2023-06-02", 8.2, [12, 18]),
        movie(14, "Velvet Hour", "A jazz pianist with stage fright takes on the residency that ruined her mentor.", "2024-03-01", 7.5, [18, 10749]),
        movie(15, "Kite Season", "A boy and his grandfather build the biggest kite their village has ever seen.", "2025-04-18", 8.3, [16, 12]),
        movie(16, "Counterweight", "A structural engineer races to stop a skyscraper she designed from becoming a monument to her mistake.", "2023-09-15", 7.3, [53, 18]),
    ]

    static func movies(for category: MovieCategory) -> [Movie] {
        switch category {
        case .trending: movies.sorted { ($0.releaseDate ?? .distantPast) > ($1.releaseDate ?? .distantPast) }
        case .popular: movies.sorted { $0.voteCount > $1.voteCount }
        case .topRated: movies.sorted { $0.voteAverage > $1.voteAverage }
        }
    }

    static func detail(for id: Movie.ID) -> MovieDetail? {
        guard let movie = movies.first(where: { $0.id == id }) else { return nil }
        let similar = movies.filter { $0.id != id && !Set($0.genreIDs).isDisjoint(with: movie.genreIDs) }
        return MovieDetail(
            id: movie.id,
            title: movie.title,
            tagline: taglines[id % taglines.count],
            overview: movie.overview,
            posterPath: movie.posterPath,
            backdropPath: movie.backdropPath,
            releaseDate: movie.releaseDate,
            runtime: 94 + (id * 7) % 50,
            voteAverage: movie.voteAverage,
            voteCount: movie.voteCount,
            genres: genres.filter { movie.genreIDs.contains($0.id) },
            cast: cast,
            videos: [Video(id: "v\(id)", key: "sample\(id)", name: "Official Trailer")],
            similar: similar
        )
    }

    static func person(for id: Person.ID) -> Person? {
        guard let member = cast.first(where: { $0.id == id }) else { return nil }
        let credits = movies.enumerated()
            .filter { $0.offset % 3 == id % 3 }
            .map { PersonCredit(movie: $0.element, character: member.character, popularity: $0.element.voteAverage) }
        return Person(
            id: member.id,
            name: member.name,
            biography: "\(member.name) is an award-winning actor known for quiet, precise performances. They began on stage before moving to film, and have since worked with some of the most celebrated directors of their generation.",
            birthday: try? Date("1984-04-12", strategy: Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day()),
            placeOfBirth: "Lisbon, Portugal",
            profilePath: member.profilePath,
            knownForDepartment: "Acting",
            credits: credits
        )
    }

    static var person: Person {
        person(for: cast[0].id)!
    }

    static var detail: MovieDetail {
        detail(for: movies[0].id)!
    }

    private static let taglines = [
        "Some signals are worth following.",
        "Every map is a promise.",
        "The night is listening.",
        "Home is a direction, not a place.",
    ]

    private static let cast: [CastMember] = [
        CastMember(id: 101, name: "Maya Linden", character: "Iris Calloway"),
        CastMember(id: 102, name: "Theo Okafor", character: "Jonah Reyes"),
        CastMember(id: 103, name: "Lena Vasquez", character: "Dr. Mara Holt"),
        CastMember(id: 104, name: "Sam Whitaker", character: "Elias"),
        CastMember(id: 105, name: "Priya Nair", character: "Commander Shah"),
        CastMember(id: 106, name: "Jules Moreau", character: "The Voice"),
    ]

    private static func movie(_ id: Int, _ title: String, _ overview: String, _ date: String, _ rating: Double, _ genres: [Int]) -> Movie {
        Movie(
            id: id,
            title: title,
            overview: overview,
            releaseDate: try? Date(date, strategy: Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day()),
            voteAverage: rating,
            voteCount: 500 + (id * 937) % 9000,
            genreIDs: genres
        )
    }
}
