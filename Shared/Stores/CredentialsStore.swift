import Combine
import Foundation
import Observation

@Observable
final class CredentialsStore {
    private(set) var isConfigured: Bool
    private(set) var isUsingStoredKey: Bool

    @ObservationIgnored private let resolver: any CredentialProviding
    @ObservationIgnored private let store: any CredentialStoring
    @ObservationIgnored private let changeSubject = PassthroughSubject<Void, Never>()

    var changes: AnyPublisher<Void, Never> {
        changeSubject.eraseToAnyPublisher()
    }

    init(resolver: any CredentialProviding, store: any CredentialStoring) {
        self.resolver = resolver
        self.store = store
        isConfigured = resolver.credential() != nil
        isUsingStoredKey = store.credential() != nil
    }

    @discardableResult
    func save(_ value: String) -> Bool {
        guard TMDBCredential(value) != nil, store.save(value.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return false
        }
        refresh()
        return true
    }

    func remove() {
        store.delete()
        refresh()
    }

    private func refresh() {
        isConfigured = resolver.credential() != nil
        isUsingStoredKey = store.credential() != nil
        changeSubject.send()
    }
}
