import Foundation
@testable import MovieFinder

nonisolated final class StubTransport: HTTPTransport, @unchecked Sendable {
    private let lock = NSLock()
    private var _requests: [URLRequest] = []
    private let handler: @Sendable (URLRequest) throws -> (Data, Int)

    init(handler: @escaping @Sendable (URLRequest) throws -> (Data, Int)) {
        self.handler = handler
    }

    convenience init(json: String, status: Int = 200) {
        self.init { _ in (Data(json.utf8), status) }
    }

    var requests: [URLRequest] {
        lock.withLock { _requests }
    }

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        lock.withLock { _requests.append(request) }
        let (data, status) = try handler(request)
        let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
        return (data, response)
    }
}

nonisolated final class RecordingMovieService: MovieService, @unchecked Sendable {
    private let lock = NSLock()
    private var _searches: [String] = []
    private var _requestedPages: [Int] = []
    private let base: MockMovieService

    init(base: MockMovieService = MockMovieService()) {
        self.base = base
    }

    var searches: [String] { lock.withLock { _searches } }
    var requestedPages: [Int] { lock.withLock { _requestedPages } }
    var isConfigured: Bool { base.isConfigured }

    func movies(in category: MovieCategory, page: Int) async throws -> Page<Movie> {
        lock.withLock { _requestedPages.append(page) }
        return try await base.movies(in: category, page: page)
    }

    func details(for id: Movie.ID) async throws -> MovieDetail {
        try await base.details(for: id)
    }

    func person(for id: Person.ID) async throws -> Person {
        try await base.person(for: id)
    }

    func search(_ query: String, page: Int) async throws -> Page<Movie> {
        lock.withLock { _searches.append(query) }
        return try await base.search(query, page: page)
    }
}

func eventually(
    timeout: Duration = .seconds(2),
    _ condition: () -> Bool
) async -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now + timeout
    while clock.now < deadline {
        if condition() { return true }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return condition()
}

extension URLRequest {
    var queryItems: [String: String] {
        let items = url.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false)?.queryItems } ?? []
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { _, last in last })
    }
}
