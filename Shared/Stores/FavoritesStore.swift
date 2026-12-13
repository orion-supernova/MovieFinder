import Combine
import Foundation
import Observation
import OSLog

@Observable
final class FavoritesStore {
    private(set) var movies: [Movie] = []
    private(set) var ids: Set<Movie.ID> = []
    let syncStatus: SyncStatus

    @ObservationIgnored private let repository: any FavoritesRepository
    @ObservationIgnored private var subscription: AnyCancellable?
    @ObservationIgnored private let logger = Logger(subsystem: "MovieFinder", category: "Favorites")

    init(repository: any FavoritesRepository, syncStatus: SyncStatus) {
        self.repository = repository
        self.syncStatus = syncStatus
        reload()
        subscription = repository.changes.sink { [weak self] in
            self?.reload()
        }
    }

    func isFavorite(_ id: Movie.ID) -> Bool {
        ids.contains(id)
    }

    func toggle(_ movie: Movie) {
        if isFavorite(movie.id) {
            remove(movie.id)
        } else {
            add(movie)
        }
    }

    func add(_ movie: Movie) {
        guard !isFavorite(movie.id) else { return }
        apply([movie] + movies)
        perform { try repository.add(movie) }
    }

    func remove(_ id: Movie.ID) {
        guard isFavorite(id) else { return }
        apply(movies.filter { $0.id != id })
        perform { try repository.remove(id) }
    }

    func reload() {
        do {
            apply(try repository.favorites())
        } catch {
            logger.error("Failed to load favorites: \(error.localizedDescription)")
        }
    }

    private func apply(_ movies: [Movie]) {
        self.movies = movies
        ids = Set(movies.map(\.id))
    }

    private func perform(_ change: () throws -> Void) {
        do {
            try change()
        } catch {
            logger.error("Failed to update favorites: \(error.localizedDescription)")
            reload()
        }
    }
}
