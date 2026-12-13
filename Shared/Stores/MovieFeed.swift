import Foundation
import Observation

@Observable
final class MovieFeed: Identifiable {
    let category: MovieCategory
    private(set) var movies: [Movie] = []
    private(set) var phase: Loadable<Void> = .idle
    private(set) var isLoadingMore = false

    @ObservationIgnored private let service: any MovieService
    @ObservationIgnored private var page = 0
    @ObservationIgnored private var totalPages = 1
    @ObservationIgnored private let prefetchDistance = 6

    var id: MovieCategory { category }

    var hasMore: Bool {
        page < totalPages
    }

    init(category: MovieCategory, service: any MovieService) {
        self.category = category
        self.service = service
    }

    func loadIfNeeded() async {
        guard case .idle = phase else { return }
        await refresh()
    }

    func refresh() async {
        if movies.isEmpty {
            phase = .loading
        }
        do {
            let result = try await service.movies(in: category, page: 1)
            page = result.page
            totalPages = result.totalPages
            movies = result.results.uniqued()
            phase = .loaded(())
        } catch is CancellationError {
            if movies.isEmpty { phase = .idle }
        } catch {
            if movies.isEmpty {
                phase = .failed(TMDBError(error))
            }
        }
    }

    func loadMore(after movie: Movie) async {
        guard hasMore, !isLoadingMore, case .loaded = phase,
              let index = movies.firstIndex(where: { $0.id == movie.id }),
              index >= movies.count - prefetchDistance
        else { return }

        isLoadingMore = true
        defer { isLoadingMore = false }

        do {
            let result = try await service.movies(in: category, page: page + 1)
            page = result.page
            totalPages = result.totalPages
            movies = (movies + result.results).uniqued()
        } catch {
            return
        }
    }

    func reset() {
        movies = []
        page = 0
        totalPages = 1
        phase = .idle
    }
}

nonisolated extension Array where Element: Identifiable {
    func uniqued() -> [Element] {
        var seen = Set<Element.ID>()
        return filter { seen.insert($0.id).inserted }
    }
}
