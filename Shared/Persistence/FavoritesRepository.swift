import Combine
import CoreData
import Foundation
import SwiftData

protocol FavoritesRepository: AnyObject {
    var changes: AnyPublisher<Void, Never> { get }
    func favorites() throws -> [Movie]
    func add(_ movie: Movie) throws
    func remove(_ id: Movie.ID) throws
}

final class SwiftDataFavoritesRepository: FavoritesRepository {
    let changes: AnyPublisher<Void, Never>

    private let container: ModelContainer
    private let context: ModelContext
    private let localChanges = PassthroughSubject<Void, Never>()

    init(container: ModelContainer) {
        self.container = container
        context = container.mainContext

        let remoteChanges = NotificationCenter.default
            .publisher(for: .NSPersistentStoreRemoteChange)
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .map { _ in () }

        changes = localChanges
            .merge(with: remoteChanges)
            .eraseToAnyPublisher()
    }

    func favorites() throws -> [Movie] {
        let descriptor = FetchDescriptor<FavoriteMovie>(sortBy: [SortDescriptor(\.addedAt, order: .reverse)])
        var seen = Set<Movie.ID>()
        return try context.fetch(descriptor)
            .filter { seen.insert($0.movieID).inserted }
            .map(\.movie)
    }

    func add(_ movie: Movie) throws {
        guard try records(for: movie.id).isEmpty else { return }
        context.insert(FavoriteMovie(movie: movie))
        try context.save()
        localChanges.send()
    }

    func remove(_ id: Movie.ID) throws {
        let matches = try records(for: id)
        guard !matches.isEmpty else { return }
        matches.forEach(context.delete)
        try context.save()
        localChanges.send()
    }

    private func records(for id: Movie.ID) throws -> [FavoriteMovie] {
        try context.fetch(FetchDescriptor<FavoriteMovie>(predicate: #Predicate { $0.movieID == id }))
    }
}

final class InMemoryFavoritesRepository: FavoritesRepository {
    private var storage: [Movie]
    private let subject = PassthroughSubject<Void, Never>()

    init(_ movies: [Movie] = []) {
        storage = movies
    }

    var changes: AnyPublisher<Void, Never> {
        subject.eraseToAnyPublisher()
    }

    func favorites() throws -> [Movie] {
        storage
    }

    func add(_ movie: Movie) throws {
        guard !storage.contains(where: { $0.id == movie.id }) else { return }
        storage.insert(movie, at: 0)
        subject.send()
    }

    func remove(_ id: Movie.ID) throws {
        storage.removeAll { $0.id == id }
        subject.send()
    }
}
