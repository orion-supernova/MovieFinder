import Foundation

nonisolated struct CacheUsage: Equatable, Sendable {
    var images: Int
    var data: Int

    var total: Int { images + data }

    static let zero = CacheUsage(images: 0, data: 0)
}

nonisolated protocol CacheManaging: Sendable {
    func usage() async -> CacheUsage
    func clear() async
}

nonisolated struct HTTPCacheManager: CacheManaging {
    var imageCache: URLCache = .images
    var dataCache: URLCache = .api
    var pipeline: ImagePipeline = .shared

    @concurrent
    func usage() async -> CacheUsage {
        CacheUsage(images: imageCache.currentDiskUsage, data: dataCache.currentDiskUsage)
    }

    @concurrent
    func clear() async {
        imageCache.removeAllCachedResponses()
        dataCache.removeAllCachedResponses()
        await pipeline.removeAllFromMemory()
    }
}

nonisolated final class InMemoryCacheManager: CacheManaging, @unchecked Sendable {
    private let lock = NSLock()
    private var current: CacheUsage

    init(_ usage: CacheUsage = CacheUsage(images: 48_000_000, data: 3_200_000)) {
        current = usage
    }

    func usage() async -> CacheUsage {
        lock.withLock { current }
    }

    func clear() async {
        lock.withLock { current = .zero }
    }
}
