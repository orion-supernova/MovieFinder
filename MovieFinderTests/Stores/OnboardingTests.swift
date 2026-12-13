import Foundation
import Testing
@testable import MovieFinder

@Suite("Onboarding")
struct OnboardingTests {
    private func defaults() -> UserDefaults {
        UserDefaults(suiteName: "OnboardingTests.\(UUID().uuidString)")!
    }

    @Test func showsWelcomeOnFirstLaunchOnly() {
        let defaults = defaults()
        let first = OnboardingStore(defaults: defaults) {}
        #expect(first.isWelcomePresented)

        first.completeWelcome()
        #expect(!first.isWelcomePresented)

        let second = OnboardingStore(defaults: defaults) {}
        #expect(!second.isWelcomePresented)
    }

    @Test func resetShowsWelcomeAgain() {
        let defaults = defaults()
        let store = OnboardingStore(defaults: defaults) {}
        store.completeWelcome()

        store.reset()

        #expect(store.isWelcomePresented)
        #expect(!store.hasCompletedWelcome)
        #expect(store.resetCount == 1)
    }

    @Test func reportsRejectedKeys() async {
        let store = OnboardingStore(defaults: defaults()) { throw TMDBError.unauthorized }

        let accepted = await store.checkKey()

        #expect(!accepted)
        #expect(store.keyCheck == .failed(.unauthorized))
        store.clearKeyError()
        #expect(store.keyCheck == .idle)
    }

    @Test func acceptsWorkingKeys() async {
        let store = OnboardingStore(defaults: defaults()) {}
        #expect(await store.checkKey())
        #expect(store.keyCheck == .idle)
    }

    @Test func namesKnownDevices() {
        #expect(DeviceModel.describe("iPhone17,5") == "iPhone17,5 (iPhone 16e)")
        #expect(DeviceModel.describe("iPhone18,1") == "iPhone18,1 (iPhone 17 Pro)")
        #expect(DeviceModel.describe("iPhone99,9") == "iPhone99,9")
        #expect(DeviceModel.describe("iPhone19,1", simulatorName: "iPhone 18 Pro") == "iPhone19,1 (iPhone 18 Pro, Simulator)")
    }
}

@Suite("Feed reset")
struct FeedResetTests {
    @Test func resetBumpsGenerationSoViewsReload() async {
        let feed = MovieFeed(category: .trending, service: MockMovieService())
        await feed.loadIfNeeded()
        #expect(!feed.movies.isEmpty)

        feed.reset()

        #expect(feed.movies.isEmpty)
        #expect(feed.generation == 1)
        await feed.loadIfNeeded()
        #expect(!feed.movies.isEmpty)
    }
}
