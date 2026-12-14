import Combine
import Foundation
import Observation

struct QueryDebouncer {
    let apply: (AnyPublisher<String, Never>) -> AnyPublisher<String, Never>

    static func debounce(for interval: DispatchQueue.SchedulerTimeType.Stride = .milliseconds(350)) -> QueryDebouncer {
        QueryDebouncer { upstream in
            upstream
                .debounce(for: interval, scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
    }

    static let immediate = QueryDebouncer { $0 }
}

@Observable
final class SearchStore {
    enum State: Equatable {
        case idle
        case searching
        case results([Movie])
        case empty
        case failed(TMDBError)
    }

    var query = "" {
        didSet { querySubject.send(query) }
    }

    private(set) var state: State = .idle
    private(set) var submittedQuery = ""

    @ObservationIgnored private let service: any MovieService
    @ObservationIgnored private let querySubject = PassthroughSubject<String, Never>()
    @ObservationIgnored private var subscription: AnyCancellable?
    @ObservationIgnored private var searchTask: Task<Void, Never>?

    init(service: any MovieService, debouncer: QueryDebouncer = .debounce()) {
        self.service = service
        subscription = debouncer
            .apply(
                querySubject
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .eraseToAnyPublisher()
            )
            .removeDuplicates()
            .sink { [weak self] query in
                self?.search(query)
            }
    }

    func retry() {
        search(submittedQuery)
    }

    private func search(_ query: String) {
        searchTask?.cancel()
        submittedQuery = query

        guard !query.isEmpty else {
            state = .idle
            return
        }

        state = .searching
        searchTask = Task { [service] in
            do {
                let page = try await service.search(query, page: 1)
                guard !Task.isCancelled else { return }
                let movies = page.results.uniqued()
                state = movies.isEmpty ? .empty : .results(movies)
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                state = .failed(TMDBError(error))
            }
        }
    }
}
