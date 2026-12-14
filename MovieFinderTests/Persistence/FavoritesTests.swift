import Combine
import Foundation
import SwiftData
import Testing
@testable import MovieFinder

@Suite("Favorites store")
struct FavoritesStoreTests {
    @Test func togglesFavorites() {
        let store = FavoritesStore(repository: InMemoryFavoritesRepository(), syncStatus: .temporary)
        let movie = SampleData.movies[0]

        store.toggle(movie)
        #expect(store.isFavorite(movie.id))
        #expect(store.movies == [movie])

        store.toggle(movie)
        #expect(!store.isFavorite(movie.id))
        #expect(store.movies.isEmpty)
    }

    @Test func newestFavoritesComeFirst() {
        let store = FavoritesStore(repository: InMemoryFavoritesRepository(), syncStatus: .temporary)
        store.add(SampleData.movies[0])
        store.add(SampleData.movies[1])
        store.add(SampleData.movies[0])

        #expect(store.movies.map(\.id) == [SampleData.movies[1].id, SampleData.movies[0].id])
    }

    @Test func reloadsWhenRepositoryChangesElsewhere() throws {
        let repository = InMemoryFavoritesRepository()
        let store = FavoritesStore(repository: repository, syncStatus: .temporary)

        try repository.add(SampleData.movies[3])

        #expect(store.isFavorite(SampleData.movies[3].id))
    }
}

@Suite("SwiftData repository")
struct SwiftDataFavoritesRepositoryTests {
    private func makeRepository() -> (SwiftDataFavoritesRepository, PersistenceController) {
        let persistence = PersistenceController.make(.inMemory)
        return (SwiftDataFavoritesRepository(container: persistence.container), persistence)
    }

    @Test func inMemoryModeReportsTemporaryStatus() {
        #expect(PersistenceController.make(.inMemory).syncStatus == .temporary)
    }

    @Test func automaticModeWithoutCloudFallsBackToLocal() {
        #expect(PersistenceController.make(.automatic(cloudContainer: nil)).syncStatus == .local)
    }

    @Test func automaticModeSkipsCloudKitWhenUnavailable() {
        let persistence = PersistenceController.make(.automatic(cloudContainer: "iCloud.example"), cloud: .unavailable)
        #expect(persistence.syncStatus == .local)
    }

    @Test func persistsAndRoundTripsMovies() throws {
        let (repository, _) = makeRepository()
        let movie = SampleData.movies[2]

        try repository.add(movie)

        let stored = try #require(try repository.favorites().first)
        #expect(stored == movie)
    }

    @Test func addingTwiceKeepsOneRecord() throws {
        let (repository, persistence) = makeRepository()

        try repository.add(SampleData.movies[0])
        try repository.add(SampleData.movies[0])

        let count = try persistence.container.mainContext.fetchCount(FetchDescriptor<FavoriteMovie>())
        #expect(count == 1)
    }

    @Test func collapsesDuplicatesFromSync() throws {
        let (repository, persistence) = makeRepository()
        let context = persistence.container.mainContext
        context.insert(FavoriteMovie(movie: SampleData.movies[0], addedAt: .now))
        context.insert(FavoriteMovie(movie: SampleData.movies[0], addedAt: .now.addingTimeInterval(-60)))
        try context.save()

        #expect(try repository.favorites().count == 1)

        try repository.remove(SampleData.movies[0].id)
        #expect(try context.fetchCount(FetchDescriptor<FavoriteMovie>()) == 0)
    }

    @Test func emitsChangesOnWrites() throws {
        let (repository, _) = makeRepository()
        var emissions = 0
        let subscription = repository.changes.sink { emissions += 1 }

        try repository.add(SampleData.movies[0])
        try repository.remove(SampleData.movies[0].id)
        try repository.remove(SampleData.movies[0].id)

        #expect(emissions == 2)
        subscription.cancel()
    }
}
