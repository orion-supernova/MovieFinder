import Foundation

enum Loadable<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(TMDBError)

    var value: Value? {
        if case .loaded(let value) = self { value } else { nil }
    }

    var error: TMDBError? {
        if case .failed(let error) = self { error } else { nil }
    }

    var isLoading: Bool {
        if case .loading = self { true } else { false }
    }
}

extension Loadable: Equatable where Value: Equatable {}
extension Loadable: Sendable where Value: Sendable {}
