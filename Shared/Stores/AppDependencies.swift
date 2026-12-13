import Foundation

struct AppDependencies {
    var movieService: any MovieService
    var imageLoader: any ImageLoading
    var cacheManager: any CacheManaging
    var credentialResolver: any CredentialProviding
    var credentialStore: any CredentialStoring
    var favoritesRepository: any FavoritesRepository
    var syncStatus: SyncStatus
    var searchDebouncer: QueryDebouncer
    var cloudSync: CloudSyncService?
    var openFavoritesStorage: (SyncStatus) -> FavoritesStorage? = { _ in nil }
    var screenCapture: any ScreenCapturing = SystemScreenCapture()
    var defaults: UserDefaults = .standard
    var showsWelcome: Bool?
    var supportEmail = AppDependencies.supportEmail
}

extension AppDependencies {
    static let iCloudContainer = "iCloud.com.muratcankoc.MovieFinder"
    static let supportEmail = "muratcankoc@gmail.com"

    static func live(_ process: ProcessInfo = .processInfo) -> AppDependencies {
        #if ICLOUD_SYNC
        var cloudContainer: String? = iCloudContainer
        #else
        var cloudContainer: String? = nil
        #endif
        var mode = PersistenceController.Mode.automatic(cloudContainer: cloudContainer)
        #if DEBUG
        if process.arguments.contains("-showcase") {
            mode = .inMemory
            cloudContainer = nil
        }
        #endif
        let persistence = PersistenceController.make(mode)
        let keychain = KeychainCredentialStore()
        let resolver = CredentialChain(providers: [EnvironmentCredentialProvider(), keychain, BundleCredentialProvider()])
        let syncContainer = cloudContainer.flatMap { CloudAvailability.hasCloudKitEntitlement(for: $0) ? $0 : nil }
        return AppDependencies(
            movieService: TMDBMovieService(credentials: resolver),
            imageLoader: ImagePipeline.shared,
            cacheManager: HTTPCacheManager(),
            credentialResolver: resolver,
            credentialStore: keychain,
            favoritesRepository: SwiftDataFavoritesRepository(container: persistence.container),
            syncStatus: persistence.syncStatus,
            searchDebouncer: .debounce(),
            cloudSync: syncContainer.map { CloudSyncService.live(containerIdentifier: $0) },
            openFavoritesStorage: { status in
                let controller: PersistenceController? = switch status {
                case .iCloud: syncContainer.flatMap { PersistenceController.iCloud($0) }
                case .local: PersistenceController.device()
                case .temporary: nil
                }
                return controller.map { FavoritesStorage(repository: SwiftDataFavoritesRepository(container: $0.container), status: $0.syncStatus) }
            }
        )
    }

    static func mock(
        service: any MovieService = MockMovieService(),
        favorites: [Movie] = [],
        credential: String? = "mock-api-key"
    ) -> AppDependencies {
        let store = InMemoryCredentialStore(credential)
        return AppDependencies(
            movieService: service,
            imageLoader: PlaceholderImageLoader(),
            cacheManager: InMemoryCacheManager(),
            credentialResolver: store,
            credentialStore: store,
            favoritesRepository: InMemoryFavoritesRepository(favorites),
            syncStatus: .temporary,
            searchDebouncer: .immediate,
            screenCapture: StubScreenCapture(),
            defaults: UserDefaults(suiteName: "MovieFinder.mock.\(UUID().uuidString)") ?? .standard,
            showsWelcome: false
        )
    }

    static var preview: AppDependencies {
        .mock(service: MockMovieService(latency: .milliseconds(400)), favorites: Array(SampleData.movies.prefix(4)))
    }

    static func uiTesting(_ process: ProcessInfo = .processInfo) -> AppDependencies {
        let arguments = process.arguments
        var dependencies = AppDependencies.mock(credential: arguments.contains("-no-api-key") ? nil : "mock-api-key")
        dependencies.showsWelcome = arguments.contains("-show-welcome")
        return dependencies
    }

    static func forCurrentProcess(_ process: ProcessInfo = .processInfo) -> AppDependencies {
        if process.arguments.contains("-ui-testing") || process.environment["XCTestConfigurationFilePath"] != nil {
            return .uiTesting(process)
        }
        return .live(process)
    }
}
