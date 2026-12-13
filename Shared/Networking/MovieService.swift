import Foundation

nonisolated protocol MovieService: Sendable {
    var isConfigured: Bool { get }
    func movies(in category: MovieCategory, page: Int) async throws -> Page<Movie>
    func details(for id: Movie.ID) async throws -> MovieDetail
    func search(_ query: String, page: Int) async throws -> Page<Movie>
    func person(for id: Person.ID) async throws -> Person
}

nonisolated protocol HTTPTransport: Sendable {
    func send(_ request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPTransport {
    nonisolated func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        try await data(for: request)
    }
}

nonisolated struct TMDBMovieService: MovieService {
    var transport: any HTTPTransport = URLSession.api
    var credentials: any CredentialProviding = CredentialChain.standard
    var language: String = Locale.preferredLanguages.first ?? "en-US"

    var isConfigured: Bool {
        credentials.credential() != nil
    }

    func movies(in category: MovieCategory, page: Int) async throws -> Page<Movie> {
        try await send(.movies(in: category, page: page))
    }

    func details(for id: Movie.ID) async throws -> MovieDetail {
        try await send(.details(for: id))
    }

    func search(_ query: String, page: Int) async throws -> Page<Movie> {
        try await send(.search(query, page: page))
    }

    func person(for id: Person.ID) async throws -> Person {
        try await send(.person(id))
    }

    @concurrent
    private func send<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response {
        guard let credential = credentials.credential() else {
            throw TMDBError.missingCredential
        }

        let request = endpoint.request(credential: credential, language: language)
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport.sendPreferringCacheWhenOffline(request)
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw TMDBError(error)
        }

        if let status = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(status) {
            switch status {
            case 401: throw TMDBError.unauthorized
            case 404: throw TMDBError.notFound
            case 429: throw TMDBError.rateLimited
            default: throw TMDBError.server(statusCode: status)
            }
        }

        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw TMDBError.decoding
        }
    }
}
