import Foundation
import Testing
@testable import MovieFinder

@Suite("Credentials")
struct CredentialTests {
    @Test func detectsCredentialKind() {
        #expect(TMDBCredential("0123456789abcdef") == .apiKey("0123456789abcdef"))
        #expect(TMDBCredential(" eyJhbGciOi.eyJzdWIiOi.c2lnbmF0dXJl ") == .readAccessToken("eyJhbGciOi.eyJzdWIiOi.c2lnbmF0dXJl"))
    }

    @Test(arguments: [nil, "", "   ", "PASTE_YOUR_TMDB_API_KEY", "$(TMDB_API_KEY)"])
    func rejectsPlaceholders(_ value: String?) {
        #expect(TMDBCredential(value) == nil)
    }

    @Test func chainUsesFirstAvailableCredential() {
        let chain = CredentialChain(providers: [
            StaticCredentialProvider(value: nil),
            InMemoryCredentialStore("first"),
            InMemoryCredentialStore("second"),
        ])
        #expect(chain.credential() == .apiKey("first"))
    }
}

@Suite("Endpoints")
struct EndpointTests {
    @Test func apiKeyIsSentAsQueryItem() {
        let request = Endpoint.movies(in: .topRated, page: 2).request(credential: .apiKey("key"), language: "tr-TR")

        #expect(request.url?.path() == "/3/movie/top_rated")
        #expect(request.queryItems["api_key"] == "key")
        #expect(request.queryItems["page"] == "2")
        #expect(request.queryItems["language"] == "tr-TR")
        #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
    }

    @Test func readAccessTokenIsSentAsBearer() {
        let request = Endpoint.details(for: 99).request(credential: .readAccessToken("token"), language: "en-US")

        #expect(request.url?.path() == "/3/movie/99")
        #expect(request.queryItems["api_key"] == nil)
        #expect(request.queryItems["append_to_response"] == "credits,videos,similar")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer token")
    }

    @Test(arguments: MovieCategory.allCases)
    func everyCategoryHasAnEndpoint(_ category: MovieCategory) {
        #expect(!Endpoint.movies(in: category, page: 1).path.isEmpty)
    }

    @Test func searchExcludesAdultContent() {
        let request = Endpoint.search("orbit", page: 1).request(credential: .apiKey("k"), language: "en")
        #expect(request.queryItems["query"] == "orbit")
        #expect(request.queryItems["include_adult"] == "false")
    }
}

@Suite("TMDB service")
struct TMDBMovieServiceTests {
    private func service(_ transport: StubTransport, credential: String? = "key") -> TMDBMovieService {
        TMDBMovieService(transport: transport, credentials: InMemoryCredentialStore(credential), language: "en-US")
    }

    @Test func decodesSuccessfulResponse() async throws {
        let transport = StubTransport(json: #"{ "page": 1, "results": [{ "id": 1, "title": "A" }], "total_pages": 1, "total_results": 1 }"#)
        let page = try await service(transport).movies(in: .popular, page: 1)

        #expect(page.results.map(\.title) == ["A"])
        #expect(transport.requests.first?.url?.path() == "/3/movie/popular")
    }

    @Test func failsFastWithoutCredential() async {
        let transport = StubTransport(json: "{}")
        await #expect(throws: TMDBError.missingCredential) {
            try await service(transport, credential: nil).movies(in: .trending, page: 1)
        }
        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [
        (401, TMDBError.unauthorized),
        (404, TMDBError.notFound),
        (429, TMDBError.rateLimited),
        (503, TMDBError.server(statusCode: 503)),
    ])
    func mapsStatusCodes(status: Int, expected: TMDBError) async {
        let transport = StubTransport(json: "{}", status: status)
        await #expect(throws: expected) {
            try await service(transport).details(for: 1)
        }
    }

    @Test func mapsMalformedPayloadToDecodingError() async {
        let transport = StubTransport(json: "not json")
        await #expect(throws: TMDBError.decoding) {
            try await service(transport).search("a", page: 1)
        }
    }

    @Test func mapsOfflineErrors() async {
        let transport = StubTransport { _ in throw URLError(.notConnectedToInternet) }
        await #expect(throws: TMDBError.offline) {
            try await service(transport).movies(in: .trending, page: 1)
        }
    }
}
