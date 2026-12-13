import CoreGraphics
import Foundation
import ImageIO

nonisolated protocol ImageLoading: Sendable {
    func image(for url: URL, maxPixelSize: Int) async throws -> CGImage
}

nonisolated enum ImageLoadingError: Error {
    case undecodable
}

actor ImagePipeline: ImageLoading {
    static let shared = ImagePipeline()

    private let transport: any HTTPTransport
    private let cache = NSCache<NSString, CGImage>()
    private var inFlight: [String: Task<CGImage, any Error>] = [:]

    init(transport: any HTTPTransport = URLSession(configuration: .imageCaching), countLimit: Int = 300) {
        self.transport = transport
        cache.countLimit = countLimit
    }

    func image(for url: URL, maxPixelSize: Int) async throws -> CGImage {
        let key = "\(url.absoluteString)#\(maxPixelSize)"
        if let cached = cache.object(forKey: key as NSString) {
            return cached
        }
        if let task = inFlight[key] {
            return try await task.value
        }

        let task = Task { [transport] in
            let (data, _) = try await transport.send(URLRequest(url: url))
            return try Self.downsample(data, maxPixelSize: maxPixelSize)
        }
        inFlight[key] = task
        defer { inFlight[key] = nil }

        let image = try await task.value
        cache.setObject(image, forKey: key as NSString)
        return image
    }

    private static func downsample(_ data: Data, maxPixelSize: Int) throws -> CGImage {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
            throw ImageLoadingError.undecodable
        }
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ] as CFDictionary
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else {
            throw ImageLoadingError.undecodable
        }
        return image
    }
}

nonisolated struct PlaceholderImageLoader: ImageLoading {
    func image(for url: URL, maxPixelSize: Int) async throws -> CGImage {
        throw ImageLoadingError.undecodable
    }
}

nonisolated extension URLSessionConfiguration {
    static var imageCaching: URLSessionConfiguration {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(memoryCapacity: 32 * 1024 * 1024, diskCapacity: 256 * 1024 * 1024)
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        return configuration
    }
}
