import Combine
import Foundation
import Observation
import SwiftUI

@Observable
final class AppModel {
    let catalog: CatalogStore
    let details: MovieDetailStore
    let favorites: FavoritesStore
    let search: SearchStore
    let credentials: CredentialsStore
    let imageLoader: any ImageLoading

    @ObservationIgnored private var subscription: AnyCancellable?

    init(dependencies: AppDependencies) {
        catalog = CatalogStore(service: dependencies.movieService)
        details = MovieDetailStore(service: dependencies.movieService)
        favorites = FavoritesStore(repository: dependencies.favoritesRepository, syncStatus: dependencies.syncStatus)
        search = SearchStore(service: dependencies.movieService, debouncer: dependencies.searchDebouncer)
        credentials = CredentialsStore(resolver: dependencies.credentialResolver, store: dependencies.credentialStore)
        imageLoader = dependencies.imageLoader

        subscription = credentials.changes.sink { [catalog, details] in
            catalog.reset()
            details.reset()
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
            .environment(model.favorites)
            .environment(model.search)
            .environment(model.credentials)
            .environment(\.imageLoader, model.imageLoader)
    }
}
