import Foundation
import Observation

@Observable
final class MovieDetailStore {
    private(set) var details: [Movie.ID: Loadable<MovieDetail>] = [:]

    @ObservationIgnored private let service: any MovieService

    init(service: any MovieService) {
        self.service = service
    }

    func state(for id: Movie.ID) -> Loadable<MovieDetail> {
        details[id] ?? .idle
    }

    func load(_ id: Movie.ID) async {
        switch state(for: id) {
        case .loading, .loaded: return
        case .idle, .failed: await fetch(id)
        }
    }

    func reload(_ id: Movie.ID) async {
        await fetch(id)
    }

    func reset() {
        details = [:]
    }

    private func fetch(_ id: Movie.ID) async {
        details[id] = .loading
        do {
            details[id] = .loaded(try await service.details(for: id))
        } catch is CancellationError {
            details[id] = .idle
        } catch {
            details[id] = .failed(TMDBError(error))
        }
    }
}
