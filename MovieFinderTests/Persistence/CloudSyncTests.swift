import Combine
import Foundation
import Testing
@testable import MovieFinder

@MainActor
final class CloudHarness {
    var account: CloudAccountStatus
    let accountChanges = PassthroughSubject<Void, Never>()
    let events = PassthroughSubject<CloudSyncEvent, Never>()
    private(set) var opened: [SyncStatus] = []
    var canOpenCloud = true
    let cloudRepository: InMemoryFavoritesRepository
    let deviceRepository = InMemoryFavoritesRepository()
    let defaults = UserDefaults(suiteName: "CloudSyncTests.\(UUID().uuidString)")!

    init(account: CloudAccountStatus, cloudFavorites: [Movie] = []) {
        self.account = account
        cloudRepository = InMemoryFavoritesRepository(cloudFavorites)
    }

    var service: CloudSyncService {
        CloudSyncService(
            accountStatus: { @MainActor [unowned self] in account },
            accountChanges: accountChanges.eraseToAnyPublisher(),
            events: events.eraseToAnyPublisher()
        )
    }

    func makeStore(favorites: FavoritesStore) -> CloudSyncStore {
        CloudSyncStore(service: service, favorites: favorites, defaults: defaults) { [unowned self] status in
            opened.append(status)
            switch status {
            case .iCloud: return canOpenCloud ? FavoritesStorage(repository: cloudRepository, status: .iCloud) : nil
            case .local: return FavoritesStorage(repository: deviceRepository, status: .local)
            case .temporary: return nil
            }
        }
    }
}

@MainActor
@Suite("iCloud sync")
struct CloudSyncTests {
    private let movies = SampleData.movies

    @Test func signedOutKeepsFavoritesOnDevice() async {
        let harness = CloudHarness(account: .noAccount)
        let favorites = FavoritesStore(repository: harness.deviceRepository, syncStatus: .local)
        let sync = harness.makeStore(favorites: favorites)

        await sync.refresh()

        #expect(sync.state == .notSignedIn)
        #expect(sync.state.actions == [.openSettings])
        #expect(favorites.syncStatus == .local)
        #expect(harness.opened.isEmpty)
    }

    @Test func signingInMovesDeviceFavoritesToICloud() async throws {
        let harness = CloudHarness(account: .noAccount, cloudFavorites: [movies[1]])
        let favorites = FavoritesStore(repository: harness.deviceRepository, syncStatus: .local)
        favorites.add(movies[0])
        let sync = harness.makeStore(favorites: favorites)
        await sync.refresh()

        harness.account = .available
        await sync.refresh()

        #expect(favorites.syncStatus == .iCloud)
        #expect(sync.state == .on(lastSync: nil, isSyncing: false))
        #expect(Set(try harness.cloudRepository.favorites().map(\.id)) == [movies[0].id, movies[1].id])
    }

    @Test func signingOutKeepsACopyOnDevice() async throws {
        let harness = CloudHarness(account: .available, cloudFavorites: [movies[0], movies[1]])
        let favorites = FavoritesStore(repository: harness.cloudRepository, syncStatus: .iCloud)
        let sync = harness.makeStore(favorites: favorites)
        await sync.refresh()

        harness.account = .noAccount
        await sync.refresh()

        #expect(sync.state == .notSignedIn)
        #expect(favorites.syncStatus == .local)
        #expect(try harness.deviceRepository.favorites().map(\.id) == [movies[0].id, movies[1].id])
        #expect(favorites.movies.map(\.id) == [movies[0].id, movies[1].id])
    }

    @Test func accountChangeTriggersACheck() async throws {
        let harness = CloudHarness(account: .available)
        let favorites = FavoritesStore(repository: harness.cloudRepository, syncStatus: .iCloud)
        let sync = harness.makeStore(favorites: favorites)
        await sync.refresh()

        harness.account = .restricted
        harness.accountChanges.send()
        try await waitUntil { sync.state == .restricted }

        #expect(favorites.syncStatus == .local)
    }

    @Test func syncEventsUpdateStatusAndRememberLastSync() async {
        let harness = CloudHarness(account: .available)
        let favorites = FavoritesStore(repository: harness.cloudRepository, syncStatus: .iCloud)
        let sync = harness.makeStore(favorites: favorites)
        await sync.refresh()
        let finished = Date(timeIntervalSince1970: 1_800_000_000)

        harness.events.send(CloudSyncEvent(isFinished: false, failure: nil, date: .now))
        #expect(sync.state.isSyncing)

        harness.events.send(CloudSyncEvent(isFinished: true, failure: nil, date: finished))
        #expect(sync.state == .on(lastSync: finished, isSyncing: false))
        #expect(sync.lastSync == finished)
    }

    @Test(arguments: [
        (CloudSyncEvent.Failure.quotaExceeded, CloudSyncState.storageFull),
        (.network, .offline),
        (.other, .paused),
    ])
    func syncFailuresExplainThemselves(failure: CloudSyncEvent.Failure, expected: CloudSyncState) async {
        let harness = CloudHarness(account: .available)
        let favorites = FavoritesStore(repository: harness.cloudRepository, syncStatus: .iCloud)
        let sync = harness.makeStore(favorites: favorites)
        await sync.refresh()

        harness.events.send(CloudSyncEvent(isFinished: true, failure: failure, date: .now))

        #expect(sync.state == expected)
        harness.events.send(CloudSyncEvent(isFinished: true, failure: nil, date: .now))
        #expect(sync.state.needsAttention == false)
    }

    @Test func retryRechecksTheAccount() async throws {
        let harness = CloudHarness(account: .temporarilyUnavailable)
        let favorites = FavoritesStore(repository: harness.cloudRepository, syncStatus: .iCloud)
        let sync = harness.makeStore(favorites: favorites)
        await sync.refresh()
        #expect(sync.state == .unavailable)
        #expect(sync.state.actions.contains(.retry))

        harness.account = .available
        sync.retry()
        try await waitUntil { !sync.state.needsAttention && sync.state != .checking }
    }

    @Test func failingToOpenICloudPausesInsteadOfLosingFavorites() async {
        let harness = CloudHarness(account: .available)
        harness.canOpenCloud = false
        let favorites = FavoritesStore(repository: harness.deviceRepository, syncStatus: .local)
        favorites.add(movies[0])
        let sync = harness.makeStore(favorites: favorites)

        await sync.refresh()

        #expect(sync.state == .paused)
        #expect(favorites.syncStatus == .local)
        #expect(favorites.movies.map(\.id) == [movies[0].id])
    }

    @Test func withoutICloudSupportItSaysSo() {
        let favorites = FavoritesStore(repository: InMemoryFavoritesRepository(), syncStatus: .local)
        let sync = CloudSyncStore(service: nil, favorites: favorites) { _ in nil }
        #expect(sync.state == .deviceOnly)

        let temporary = FavoritesStore(repository: InMemoryFavoritesRepository(), syncStatus: .temporary)
        #expect(CloudSyncStore(service: nil, favorites: temporary) { _ in nil }.state == .notSaved)
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        for _ in 0..<100 where !condition() {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(condition())
    }
}
