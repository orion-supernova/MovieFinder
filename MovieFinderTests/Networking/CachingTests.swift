import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import MovieFinder

@Suite("Caching")
struct CachingTests {
    @Test func servesCachedResponseWhenOffline() async throws {
        let transport = StubTransport { request in
            guard request.cachePolicy == .returnCacheDataDontLoad else {
                throw URLError(.notConnectedToInternet)
            }
            return (Data(#"{ "page": 1, "results": [{ "id": 3, "title": "Cached" }], "total_pages": 1, "total_results": 1 }"#.utf8), 200)
        }
        let service = TMDBMovieService(transport: transport, credentials: InMemoryCredentialStore("key"), language: "en")

        let page = try await service.movies(in: .popular, page: 1)

        #expect(page.results.map(\.title) == ["Cached"])
        #expect(transport.requests.map(\.cachePolicy) == [.useProtocolCachePolicy, .returnCacheDataDontLoad])
    }

    @Test func reportsOfflineWhenNothingIsCached() async {
        let transport = StubTransport { _ in throw URLError(.notConnectedToInternet) }
        let service = TMDBMovieService(transport: transport, credentials: InMemoryCredentialStore("key"), language: "en")

        await #expect(throws: TMDBError.offline) {
            try await service.details(for: 1)
        }
    }

    @Test func doesNotRetryOnServerErrors() async {
        let transport = StubTransport(json: "{}", status: 500)
        let service = TMDBMovieService(transport: transport, credentials: InMemoryCredentialStore("key"), language: "en")

        await #expect(throws: TMDBError.server(statusCode: 500)) {
            try await service.search("a", page: 1)
        }
        #expect(transport.requests.count == 1)
    }

    @Test func cachesAreConfiguredForHTTPSemantics() {
        let configuration = URLSessionConfiguration.cached(by: .api, timeout: 20)
        #expect(configuration.requestCachePolicy == .useProtocolCachePolicy)
        #expect(configuration.urlCache === URLCache.api)
        #expect(URLCache.images.diskCapacity >= 500 * 1024 * 1024)
    }
}

@Suite("Image pipeline")
struct ImagePipelineTests {
    private let url = URL(string: "https://image.tmdb.org/t/p/w500/poster.png")!

    @Test func decodesAndDownsamples() async throws {
        let pipeline = ImagePipeline(transport: StubTransport { _ in (try Self.png(width: 400, height: 600), 200) })

        let image = try await pipeline.image(for: url, maxPixelSize: 150)

        #expect(max(image.width, image.height) == 150)
    }

    @Test func servesRepeatedRequestsFromMemory() async throws {
        let transport = StubTransport { _ in (try Self.png(width: 20, height: 30), 200) }
        let pipeline = ImagePipeline(transport: transport)

        _ = try await pipeline.image(for: url, maxPixelSize: 100)
        _ = try await pipeline.image(for: url, maxPixelSize: 100)

        #expect(transport.requests.count == 1)
    }

    @Test func coalescesConcurrentRequests() async throws {
        let transport = StubTransport { _ in
            Thread.sleep(forTimeInterval: 0.05)
            return (try Self.png(width: 20, height: 30), 200)
        }
        let pipeline = ImagePipeline(transport: transport)

        async let first = pipeline.image(for: url, maxPixelSize: 100)
        async let second = pipeline.image(for: url, maxPixelSize: 100)
        async let third = pipeline.image(for: url, maxPixelSize: 100)
        _ = try await (first, second, third)

        #expect(transport.requests.count == 1)
    }

    @Test func rejectsErrorResponses() async {
        let pipeline = ImagePipeline(transport: StubTransport(json: "", status: 404))

        await #expect(throws: ImageLoadingError.self) {
            try await pipeline.image(for: url, maxPixelSize: 100)
        }
    }

    nonisolated private static func png(width: Int, height: Int) throws -> Data {
        let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.setFillColor(CGColor(red: 1, green: 0.4, blue: 0.2, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let data = NSMutableData()
        let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, context.makeImage()!, nil)
        CGImageDestinationFinalize(destination)
        return data as Data
    }
}
