import CoreGraphics
import Foundation
import ImageIO

nonisolated protocol ImageLoading: Sendable {
    func image(for url: URL, maxPixelSize: Int) async throws -> CGImage
}

nonisolated enum ImageLoadingError: Error {
    case undecodable
    case badResponse
}

actor ImagePipeline: ImageLoading {
    static let shared = ImagePipeline()

    private let transport: any HTTPTransport
    private let memory = NSCache<NSString, CGImage>()
    private var inFlight: [String: Task<CGImage, any Error>] = [:]

    init(transport: any HTTPTransport = URLSession.images, memoryLimitMegabytes: Int = 120) {
        self.transport = transport
        memory.totalCostLimit = memoryLimitMegabytes * 1024 * 1024
    }

    func image(for url: URL, maxPixelSize: Int) async throws -> CGImage {
        let key = "\(url.absoluteString)#\(maxPixelSize)" as NSString
        if let cached = memory.object(forKey: key) {
            return cached
        }
        if let running = inFlight[key as String] {
            return try await running.value
        }

        let task = Task { [transport] in
            let (data, response) = try await transport.sendPreferringCacheWhenOffline(URLRequest(url: url))
            if let status = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(status) {
                throw ImageLoadingError.badResponse
            }
            return try await Self.decode(data, maxPixelSize: maxPixelSize)
        }
        inFlight[key as String] = task
        defer { inFlight[key as String] = nil }

        let image = try await task.value
        memory.setObject(image, forKey: key, cost: image.bytesPerRow * image.height)
        return image
    }

    func removeAllFromMemory() {
        memory.removeAllObjects()
    }

    @concurrent
    private static func decode(_ data: Data, maxPixelSize: Int) async throws -> CGImage {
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
