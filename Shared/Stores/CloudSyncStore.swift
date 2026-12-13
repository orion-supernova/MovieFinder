import Combine
import Foundation
import Observation
import OSLog

enum CloudSyncState: Equatable {
    case checking
    case on(lastSync: Date?, isSyncing: Bool)
    case notSignedIn
    case restricted
    case unavailable
    case storageFull
    case offline
    case paused
    case deviceOnly
    case notSaved

    enum Action: Equatable {
        case retry
        case openSettings
    }
}

struct FavoritesStorage {
    let repository: any FavoritesRepository
    let status: SyncStatus
}

@Observable
final class CloudSyncStore {
    private(set) var state: CloudSyncState

    @ObservationIgnored private let service: CloudSyncService?
    @ObservationIgnored private let favorites: FavoritesStore
    @ObservationIgnored private let openStorage: (SyncStatus) -> FavoritesStorage?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var subscriptions: Set<AnyCancellable> = []
    @ObservationIgnored private let logger = Logger(subsystem: "MovieFinder", category: "CloudSync")

    static let lastSyncKey = "cloudSync.lastSync"

    init(
        service: CloudSyncService?,
        favorites: FavoritesStore,
        defaults: UserDefaults = .standard,
        openStorage: @escaping (SyncStatus) -> FavoritesStorage?
    ) {
        self.service = service
        self.favorites = favorites
        self.defaults = defaults
        self.openStorage = openStorage

        if favorites.syncStatus == .temporary {
            state = .notSaved
        } else if service == nil {
            state = .deviceOnly
        } else {
            state = .checking
        }

        guard let service, favorites.syncStatus != .temporary else { return }

        service.accountChanges
            .sink { [weak self] in
                Task { await self?.refresh() }
            }
            .store(in: &subscriptions)

        service.events
            .sink { [weak self] event in
                self?.handle(event)
            }
            .store(in: &subscriptions)
    }

    var lastSync: Date? {
        defaults.object(forKey: Self.lastSyncKey) as? Date
    }

    var diagnosticName: String {
        switch state {
        case .checking: "Checking"
        case .on: "iCloud"
        case .notSignedIn: "iCloud signed out"
        case .restricted: "iCloud restricted"
        case .unavailable: "iCloud unavailable"
        case .storageFull: "iCloud storage full"
        case .offline: "iCloud offline"
        case .paused: "iCloud paused"
        case .deviceOnly: "Local"
        case .notSaved: "In-memory"
        }
    }

    func refresh() async {
        guard let service, favorites.syncStatus != .temporary else { return }
        apply(await service.accountStatus())
    }

    func retry() {
        if state != .notSaved, state != .deviceOnly {
            state = .checking
        }
        Task { await refresh() }
    }

    private func apply(_ account: CloudAccountStatus) {
        switch account {
        case .available:
            if favorites.syncStatus != .iCloud, !switchStorage(to: .iCloud) {
                state = .paused
                return
            }
            switch state {
            case .on, .storageFull, .offline, .paused:
                break
            default:
                state = .on(lastSync: lastSync, isSyncing: false)
            }
        case .noAccount:
            moveToDevice()
            state = .notSignedIn
        case .restricted:
            moveToDevice()
            state = .restricted
        case .temporarilyUnavailable:
            state = .unavailable
        }
    }

    private func handle(_ event: CloudSyncEvent) {
        guard favorites.syncStatus == .iCloud else { return }
        guard event.isFinished else {
            if case .on(let lastSync, _) = state {
                state = .on(lastSync: lastSync, isSyncing: true)
            }
            return
        }
        switch event.failure {
        case nil:
            defaults.set(event.date, forKey: Self.lastSyncKey)
            state = .on(lastSync: event.date, isSyncing: false)
        case .quotaExceeded:
            state = .storageFull
        case .network:
            state = .offline
        case .notAuthenticated:
            Task { await refresh() }
        case .other:
            state = .paused
        }
    }

    private func moveToDevice() {
        guard favorites.syncStatus == .iCloud else { return }
        if !switchStorage(to: .local) {
            logger.error("Couldn't open device storage after leaving iCloud")
        }
    }

    @discardableResult
    private func switchStorage(to status: SyncStatus) -> Bool {
        guard let storage = openStorage(status) else { return false }
        logger.info("Moving favorites to \(storage.status.diagnosticName)")
        favorites.move(to: storage.repository, status: storage.status)
        return true
    }
}
