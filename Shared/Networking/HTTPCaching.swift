import Foundation

nonisolated extension URLCache {
    static let api = URLCache.make(directory: "API", memoryMegabytes: 10, diskMegabytes: 100)
    static let images = URLCache.make(directory: "Images", memoryMegabytes: 20, diskMegabytes: 500)

    private static func make(directory: String, memoryMegabytes: Int, diskMegabytes: Int) -> URLCache {
        let root = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return URLCache(
            memoryCapacity: memoryMegabytes * 1024 * 1024,
            diskCapacity: diskMegabytes * 1024 * 1024,
            directory: root.appending(path: "HTTP/\(directory)", directoryHint: .isDirectory)
        )
    }
}

nonisolated extension URLSession {
    static let api = URLSession(configuration: .cached(by: .api, timeout: 20))
    static let images = URLSession(configuration: .cached(by: .images, timeout: 30))
}

nonisolated extension URLSessionConfiguration {
    static func cached(by cache: URLCache, timeout: TimeInterval) -> URLSessionConfiguration {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = cache
        configuration.requestCachePolicy = .useProtocolCachePolicy
        configuration.timeoutIntervalForRequest = timeout
        configuration.waitsForConnectivity = false
        configuration.httpMaximumConnectionsPerHost = 6
        return configuration
    }
}

nonisolated extension HTTPTransport {
    func sendPreferringCacheWhenOffline(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await send(request)
        } catch let error as URLError where error.isConnectivityFailure {
            var cachedRequest = request
            cachedRequest.cachePolicy = .returnCacheDataDontLoad
            guard let cached = try? await send(cachedRequest) else { throw error }
            return cached
        }
    }
}

nonisolated extension URLError {
    var isConnectivityFailure: Bool {
        [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .timedOut, .cannotConnectToHost, .cannotFindHost]
            .contains(code)
    }
}
