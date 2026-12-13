import Foundation
import Observation

@Observable
final class ResourceStore<Key: Hashable & Sendable, Value: Sendable> {
    private(set) var states: [Key: Loadable<Value>] = [:]

    @ObservationIgnored private let fetch: @Sendable (Key) async throws -> Value

    init(fetch: @escaping @Sendable (Key) async throws -> Value) {
        self.fetch = fetch
    }

    func state(for key: Key) -> Loadable<Value> {
        states[key] ?? .idle
    }

    func load(_ key: Key) async {
        switch state(for: key) {
        case .loading, .loaded: return
        case .idle, .failed: await perform(key)
        }
    }

    func reload(_ key: Key) async {
        await perform(key)
    }

    func reset() {
        states = [:]
    }

    private func perform(_ key: Key) async {
        states[key] = .loading
        do {
            states[key] = .loaded(try await fetch(key))
        } catch is CancellationError {
            states[key] = .idle
        } catch {
            states[key] = .failed(TMDBError(error))
        }
    }
}

typealias MovieDetailStore = ResourceStore<Movie.ID, MovieDetail>
typealias PersonStore = ResourceStore<Person.ID, Person>

extension ResourceStore where Key == Movie.ID, Value == MovieDetail {
    convenience init(service: any MovieService) {
        self.init { try await service.details(for: $0) }
    }
}

extension ResourceStore where Key == Person.ID, Value == Person {
    convenience init(peopleFrom service: any MovieService) {
        self.init { try await service.person(for: $0) }
    }
}
