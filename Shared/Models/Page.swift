import Foundation

nonisolated struct Page<Element: Decodable & Sendable>: Decodable, Sendable {
    let page: Int
    let results: [Element]
    let totalPages: Int
    let totalResults: Int

    init(page: Int, results: [Element], totalPages: Int, totalResults: Int) {
        self.page = page
        self.results = results
        self.totalPages = totalPages
        self.totalResults = totalResults
    }

    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }

    var hasMore: Bool {
        page < totalPages
    }
}

extension Page: Equatable where Element: Equatable {}
