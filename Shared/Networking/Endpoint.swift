import Foundation

nonisolated struct Endpoint: Hashable, Sendable {
    let path: String
    var queryItems: [URLQueryItem] = []

    static func movies(in category: MovieCategory, page: Int) -> Endpoint {
        let path = switch category {
        case .trending: "trending/movie/day"
        case .popular: "movie/popular"
        case .topRated: "movie/top_rated"
        }
        return Endpoint(path: path, queryItems: [URLQueryItem(name: "page", value: String(page))])
    }

    static func details(for id: Movie.ID) -> Endpoint {
        Endpoint(
            path: "movie/\(id)",
            queryItems: [URLQueryItem(name: "append_to_response", value: "credits,videos,similar")]
        )
    }

    static func person(_ id: Person.ID) -> Endpoint {
        Endpoint(
            path: "person/\(id)",
            queryItems: [URLQueryItem(name: "append_to_response", value: "movie_credits")]
        )
    }

    static func search(_ query: String, page: Int) -> Endpoint {
        Endpoint(
            path: "search/movie",
            queryItems: [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "include_adult", value: "false"),
            ]
        )
    }

    func request(
        baseURL: URL = URL(string: "https://api.themoviedb.org/3")!,
        credential: TMDBCredential,
        language: String
    ) -> URLRequest {
        var items = queryItems
        items.append(URLQueryItem(name: "language", value: language))

        var request: URLRequest
        switch credential {
        case .apiKey(let key):
            items.append(URLQueryItem(name: "api_key", value: key))
            request = URLRequest(url: baseURL.appending(path: path).appending(queryItems: items))
        case .readAccessToken(let token):
            request = URLRequest(url: baseURL.appending(path: path).appending(queryItems: items))
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }
}
