import Foundation
import Observation

@Observable
final class CatalogStore {
    let feeds: [MovieCategory: MovieFeed]

    init(service: any MovieService, categories: [MovieCategory] = MovieCategory.allCases) {
        feeds = Dictionary(uniqueKeysWithValues: categories.map { ($0, MovieFeed(category: $0, service: service)) })
    }

    func feed(for category: MovieCategory) -> MovieFeed {
        guard let feed = feeds[category] else {
            preconditionFailure("No feed registered for \(category)")
        }
        return feed
    }

    func reset() {
        feeds.values.forEach { $0.reset() }
    }
}
