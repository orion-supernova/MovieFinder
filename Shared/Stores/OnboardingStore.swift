import Foundation
import Observation

@Observable
final class OnboardingStore {
    enum KeyCheck: Equatable {
        case idle
        case checking
        case failed(TMDBError)
    }

    private(set) var isWelcomePresented: Bool
    private(set) var keyCheck: KeyCheck = .idle
    private(set) var resetCount = 0

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let verifyKey: () async throws -> Void

    static let completedKey = "onboarding.welcomeCompleted"

    init(defaults: UserDefaults, showsWelcome: Bool? = nil, verifyKey: @escaping () async throws -> Void) {
        self.defaults = defaults
        self.verifyKey = verifyKey
        isWelcomePresented = showsWelcome ?? !defaults.bool(forKey: Self.completedKey)
    }

    var hasCompletedWelcome: Bool {
        defaults.bool(forKey: Self.completedKey)
    }

    func checkKey() async -> Bool {
        keyCheck = .checking
        do {
            try await verifyKey()
            keyCheck = .idle
            return true
        } catch {
            keyCheck = .failed(TMDBError(error))
            return false
        }
    }

    func clearKeyError() {
        keyCheck = .idle
    }

    func completeWelcome() {
        defaults.set(true, forKey: Self.completedKey)
        isWelcomePresented = false
    }

    func reset() {
        defaults.removeObject(forKey: Self.completedKey)
        keyCheck = .idle
        resetCount += 1
        isWelcomePresented = true
    }
}
