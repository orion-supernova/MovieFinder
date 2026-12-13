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
    var persistence: PersistenceController?
    var screenCapture: any ScreenCapturing = SystemScreenCapture()
    var supportEmail = AppDependencies.supportEmail
}

extension AppDependencies {
    static let iCloudContainer = "iCloud.com.muratcankoc.MovieFinder"
    static let supportEmail = "muratcankoc@gmail.com"

    static func live() -> AppDependencies {
        #if ICLOUD_SYNC
        let persistence = PersistenceController.make(.automatic(cloudContainer: iCloudContainer))
        #else
        let persistence = PersistenceController.make(.automatic(cloudContainer: nil))
        #endif
        let keychain = KeychainCredentialStore()
        let resolver = CredentialChain(providers: [EnvironmentCredentialProvider(), keychain, BundleCredentialProvider()])
        return AppDependencies(
            movieService: TMDBMovieService(credentials: resolver),
            imageLoader: ImagePipeline.shared,
            cacheManager: HTTPCacheManager(),
            credentialResolver: resolver,
            credentialStore: keychain,
            favoritesRepository: SwiftDataFavoritesRepository(container: persistence.container),
            syncStatus: persistence.syncStatus,
            searchDebouncer: .debounce(),
            persistence: persistence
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
            persistence: nil,
            screenCapture: StubScreenCapture()
        )
    }

    static var preview: AppDependencies {
        .mock(service: MockMovieService(latency: .milliseconds(400)), favorites: Array(SampleData.movies.prefix(4)))
    }

    static var uiTesting: AppDependencies {
        .mock()
    }

    static func forCurrentProcess(_ process: ProcessInfo = .processInfo) -> AppDependencies {
        if process.arguments.contains("-ui-testing") || process.environment["XCTestConfigurationFilePath"] != nil {
            return .uiTesting
        }
        return .live()
    }
}
