import Foundation
import Testing
@testable import MovieFinder

@Suite("Movie feed")
struct MovieFeedTests {
    @Test func loadsFirstPageOnce() async {
        let service = RecordingMovieService()
        let feed = MovieFeed(category: .trending, service: service)

        await feed.loadIfNeeded()
        await feed.loadIfNeeded()

        #expect(feed.movies.count == 8)
        #expect(feed.phase.error == nil)
        #expect(service.requestedPages == [1])
    }

    @Test func paginatesNearTheEndAndDeduplicates() async throws {
        let service = RecordingMovieService()
        let feed = MovieFeed(category: .popular, service: service)
        await feed.refresh()

        await feed.loadMore(after: feed.movies[0])
        #expect(service.requestedPages == [1])

        await feed.loadMore(after: try #require(feed.movies.last))
        #expect(service.requestedPages == [1, 2])
        #expect(feed.movies.count == SampleData.movies.count)
        #expect(Set(feed.movies.map(\.id)).count == feed.movies.count)
        #expect(!feed.hasMore)
    }

    @Test func surfacesErrorsWhenEmpty() async {
        let feed = MovieFeed(category: .topRated, service: MockMovieService(failure: .offline))
        await feed.refresh()

        #expect(feed.phase.error == .offline)
        #expect(feed.movies.isEmpty)
    }

    @Test func resetReturnsToIdle() async {
        let feed = MovieFeed(category: .topRated, service: MockMovieService())
        await feed.refresh()
        feed.reset()

        #expect(feed.movies.isEmpty)
        if case .idle = feed.phase {} else {
            Issue.record("Expected idle phase after reset")
        }
    }
}

@Suite("Movie details")
struct MovieDetailStoreTests {
    @Test func cachesLoadedDetails() async {
        let store = MovieDetailStore(service: MockMovieService())
        await store.load(1)

        #expect(store.state(for: 1).value?.title == SampleData.movies[0].title)
        #expect(store.state(for: 2).value == nil)
    }

    @Test func reportsMissingMovies() async {
        let store = MovieDetailStore(service: MockMovieService())
        await store.load(9999)

        #expect(store.state(for: 9999).error == .notFound)
    }
}

@Suite("Search")
struct SearchStoreTests {
    @Test func publishesResultsForQuery() async {
        let service = RecordingMovieService()
        let store = SearchStore(service: service, debouncer: .immediate)

        store.query = "  orbit "

        #expect(await eventually { store.state == .results([SampleData.movies[0]]) })
        #expect(service.searches == ["orbit"])
        #expect(store.submittedQuery == "orbit")
    }

    @Test func ignoresDuplicateQueries() async {
        let service = RecordingMovieService()
        let store = SearchStore(service: service, debouncer: .immediate)

        store.query = "glass"
        store.query = "glass "
        store.query = " glass"

        #expect(await eventually { store.state != .searching && store.state != .idle })
        #expect(service.searches == ["glass"])
    }

    @Test func reportsEmptyResults() async {
        let store = SearchStore(service: MockMovieService(), debouncer: .immediate)
        store.query = "zzzz"

        #expect(await eventually { store.state == .empty })
    }

    @Test func clearingQueryReturnsToIdle() async {
        let store = SearchStore(service: MockMovieService(), debouncer: .immediate)
        store.query = "kite"
        #expect(await eventually { store.state != .searching && store.state != .idle })

        store.query = ""
        #expect(store.state == .idle)
    }

    @Test func surfacesFailures() async {
        let store = SearchStore(service: MockMovieService(failure: .rateLimited), debouncer: .immediate)
        store.query = "kite"

        #expect(await eventually { store.state == .failed(.rateLimited) })
    }

    @Test func debouncesRapidTyping() async {
        let service = RecordingMovieService()
        let store = SearchStore(service: service, debouncer: .debounce(for: .milliseconds(50)))

        for prefix in ["k", "ki", "kit", "kite"] {
            store.query = prefix
        }

        #expect(await eventually { store.state != .idle && store.state != .searching })
        #expect(service.searches == ["kite"])
    }
}

@Suite("Credentials store")
struct CredentialsStoreTests {
    @Test func savingValidKeyNotifiesObservers() {
        let keychain = InMemoryCredentialStore()
        let store = CredentialsStore(resolver: keychain, store: keychain)
        var notifications = 0
        let subscription = store.changes.sink { notifications += 1 }

        #expect(!store.isConfigured)
        #expect(store.save("abcdef123456"))
        #expect(store.isConfigured)
        #expect(store.isUsingStoredKey)
        #expect(notifications == 1)

        store.remove()
        #expect(!store.isConfigured)
        #expect(notifications == 2)
        subscription.cancel()
    }

    @Test func rejectsBlankKeys() {
        let keychain = InMemoryCredentialStore()
        let store = CredentialsStore(resolver: keychain, store: keychain)

        #expect(!store.save("   "))
        #expect(!store.isConfigured)
    }

    @Test func savingKeyResetsCatalog() async {
        let model = AppModel(dependencies: .mock(credential: nil))
        let feed = model.catalog.feed(for: .trending)
        await feed.refresh()
        #expect(!feed.movies.isEmpty)

        model.credentials.save("new-key")

        #expect(feed.movies.isEmpty)
    }
}

@Suite("Storage")
struct StorageStoreTests {
    @Test func reportsAndClearsUsage() async {
        let store = StorageStore(manager: InMemoryCacheManager(CacheUsage(images: 2_000, data: 500)))

        #expect(store.usage == nil)
        await store.refresh()
        #expect(store.usage?.total == 2_500)

        await store.clear()
        #expect(store.usage == .zero)
        #expect(!store.isClearing)
    }
}
