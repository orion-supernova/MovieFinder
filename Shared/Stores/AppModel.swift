import Combine
import Foundation
import Observation
import SwiftUI

@Observable
final class AppModel {
    let catalog: CatalogStore
    let details: MovieDetailStore
    let people: PersonStore
    let favorites: FavoritesStore
    let cloudSync: CloudSyncStore
    let search: SearchStore
    let credentials: CredentialsStore
    let storage: StorageStore
    let feedback: FeedbackStore
    let onboarding: OnboardingStore
    let imageLoader: any ImageLoading

    @ObservationIgnored private var subscription: AnyCancellable?

    init(dependencies: AppDependencies) {
        catalog = CatalogStore(service: dependencies.movieService)
        details = MovieDetailStore(service: dependencies.movieService)
        people = PersonStore(peopleFrom: dependencies.movieService)
        favorites = FavoritesStore(repository: dependencies.favoritesRepository, syncStatus: dependencies.syncStatus)
        search = SearchStore(service: dependencies.movieService, debouncer: dependencies.searchDebouncer)
        credentials = CredentialsStore(resolver: dependencies.credentialResolver, store: dependencies.credentialStore)
        storage = StorageStore(manager: dependencies.cacheManager)
        let cloudSync = CloudSyncStore(
            service: dependencies.cloudSync,
            favorites: favorites,
            defaults: dependencies.defaults,
            openStorage: dependencies.openFavoritesStorage
        )
        self.cloudSync = cloudSync
        feedback = FeedbackStore(recipient: dependencies.supportEmail, capture: dependencies.screenCapture) {
            .current(sync: cloudSync.diagnosticName)
        }
        imageLoader = dependencies.imageLoader
        let service = dependencies.movieService
        onboarding = OnboardingStore(defaults: dependencies.defaults, showsWelcome: dependencies.showsWelcome) {
            _ = try await service.movies(in: .trending, page: 1)
        }

        subscription = credentials.changes.sink { [catalog, details, people] in
            catalog.reset()
            details.reset()
            people.reset()
        }
    }
}

extension EnvironmentValues {
    @Entry var imageLoader: any ImageLoading = ImagePipeline.shared
}

extension View {
    func environment(_ model: AppModel) -> some View {
        environment(model.catalog)
            .environment(model.details)
            .environment(model.people)
            .environment(model.favorites)
            .environment(model.cloudSync)
            .environment(model.search)
            .environment(model.credentials)
            .environment(model.storage)
            .environment(model.feedback)
            .environment(model.onboarding)
            .environment(\.imageLoader, model.imageLoader)
    }
}
