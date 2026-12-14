import Foundation

nonisolated struct MockMovieService: MovieService {
    var latency: Duration = .zero
    var failure: TMDBError?
    var pageSize = 8

    var isConfigured: Bool {
        failure != .missingCredential
    }

    func movies(in category: MovieCategory, page: Int) async throws -> Page<Movie> {
        try await simulate()
        let catalog = SampleData.movies(for: category)
        return paginate(catalog, page: page)
    }

    func details(for id: Movie.ID) async throws -> MovieDetail {
        try await simulate()
        guard let detail = SampleData.detail(for: id) else {
            throw TMDBError.notFound
        }
        return detail
    }

    func person(for id: Person.ID) async throws -> Person {
        try await simulate()
        guard let person = SampleData.person(for: id) else {
            throw TMDBError.notFound
        }
        return person
    }

    func search(_ query: String, page: Int) async throws -> Page<Movie> {
        try await simulate()
        let matches = SampleData.movies.filter { $0.title.localizedStandardContains(query) }
        return paginate(matches, page: page)
    }

    private func simulate() async throws {
        if latency > .zero {
            try await Task.sleep(for: latency)
        }
        if let failure {
            throw failure
        }
    }

    private func paginate(_ movies: [Movie], page: Int) -> Page<Movie> {
        let totalPages = max(1, Int((Double(movies.count) / Double(pageSize)).rounded(.up)))
        let start = (page - 1) * pageSize
        let slice = start < movies.count ? Array(movies[start..<min(start + pageSize, movies.count)]) : []
        return Page(page: page, results: slice, totalPages: totalPages, totalResults: movies.count)
    }
}
