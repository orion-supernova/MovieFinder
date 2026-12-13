import Foundation
import OSLog
import SwiftData

enum SyncStatus: Equatable, Sendable {
    case iCloud
    case local
    case temporary

    var title: LocalizedStringResource {
        switch self {
        case .iCloud: "Syncing with iCloud"
        case .local: "Saved on This Device"
        case .temporary: "Not Saved"
        }
    }

    var systemImage: String {
        switch self {
        case .iCloud: "checkmark.icloud"
        case .local: "internaldrive"
        case .temporary: "exclamationmark.icloud"
        }
    }

    nonisolated var diagnosticName: String {
        switch self {
        case .iCloud: "iCloud"
        case .local: "Local"
        case .temporary: "In-memory"
        }
    }
}

struct PersistenceController {
    enum Mode: Equatable {
        case automatic(cloudContainer: String?)
        case local
        case inMemory
    }

    let container: ModelContainer
    let syncStatus: SyncStatus

    private static let logger = Logger(subsystem: "MovieFinder", category: "Persistence")
    private static let schema = Schema([FavoriteMovie.self])

    static func make(_ mode: Mode, cloud: CloudAvailability = .system) -> PersistenceController {
        switch mode {
        case .automatic(let cloudContainer):
            if let cloudContainer, cloud.canSync(cloudContainer), let controller = iCloud(cloudContainer) {
                return controller
            }
            return make(.local, cloud: cloud)
        case .local:
            if let controller = device() {
                return controller
            }
            return make(.inMemory, cloud: cloud)
        case .inMemory:
            let configuration = ModelConfiguration("Favorites", schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
            let container = try! ModelContainer(for: schema, configurations: configuration)
            return PersistenceController(container: container, syncStatus: .temporary)
        }
    }

    static func iCloud(_ cloudContainer: String) -> PersistenceController? {
        do {
            let configuration = ModelConfiguration("CloudFavorites", schema: schema, cloudKitDatabase: .private(cloudContainer))
            return PersistenceController(container: try ModelContainer(for: schema, configurations: configuration), syncStatus: .iCloud)
        } catch {
            logger.error("Couldn't open the iCloud store: \(error.localizedDescription)")
            return nil
        }
    }

    static func device() -> PersistenceController? {
        do {
            let configuration = ModelConfiguration("Favorites", schema: schema, cloudKitDatabase: .none)
            return PersistenceController(container: try ModelContainer(for: schema, configurations: configuration), syncStatus: .local)
        } catch {
            logger.error("Falling back to in-memory storage: \(error.localizedDescription)")
            return nil
        }
    }
}
