import CloudKit
import Combine
import CoreData
import Foundation
import OSLog

enum CloudAccountStatus: Equatable, Sendable {
    case available
    case noAccount
    case restricted
    case temporarilyUnavailable
}

struct CloudSyncEvent: Equatable, Sendable {
    enum Failure: Equatable, Sendable {
        case quotaExceeded
        case network
        case notAuthenticated
        case other
    }

    var isFinished: Bool
    var failure: Failure?
    var date: Date
}

struct CloudSyncService {
    var accountStatus: () async -> CloudAccountStatus
    var accountChanges: AnyPublisher<Void, Never>
    var events: AnyPublisher<CloudSyncEvent, Never>
}

extension CloudSyncService {
    static func live(containerIdentifier: String) -> CloudSyncService {
        let container = CKContainer(identifier: containerIdentifier)

        let accountChanges = NotificationCenter.default.publisher(for: .CKAccountChanged)
            .merge(with: NotificationCenter.default.publisher(for: .NSUbiquityIdentityDidChange))
            .receive(on: DispatchQueue.main)
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .map { _ in () }
            .eraseToAnyPublisher()

        let events = NotificationCenter.default.publisher(for: NSPersistentCloudKitContainer.eventChangedNotification)
            .receive(on: DispatchQueue.main)
            .compactMap { notification -> CloudSyncEvent? in
                guard let event = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey] as? NSPersistentCloudKitContainer.Event else {
                    return nil
                }
                return CloudSyncEvent(event)
            }
            .eraseToAnyPublisher()

        return CloudSyncService(
            accountStatus: {
                do {
                    let status = try await container.accountStatus()
                    Logger(subsystem: "MovieFinder", category: "CloudSync").notice("iCloud account status: \(status.rawValue, privacy: .public)")
                    return CloudAccountStatus(status)
                } catch {
                    Logger(subsystem: "MovieFinder", category: "CloudSync").error("iCloud account check failed: \(error, privacy: .public)")
                    return .temporarilyUnavailable
                }
            },
            accountChanges: accountChanges,
            events: events
        )
    }
}

extension CloudAccountStatus {
    nonisolated init(_ status: CKAccountStatus) {
        switch status {
        case .available: self = .available
        case .noAccount: self = .noAccount
        case .restricted: self = .restricted
        default: self = .temporarilyUnavailable
        }
    }
}

extension CloudSyncEvent {
    nonisolated init(_ event: NSPersistentCloudKitContainer.Event) {
        isFinished = event.endDate != nil
        date = event.endDate ?? event.startDate
        if event.endDate == nil || event.succeeded {
            failure = nil
        } else {
            failure = Failure(event.error)
        }
    }
}

extension CloudSyncEvent.Failure {
    nonisolated init(_ error: (any Error)?) {
        switch (error as? CKError)?.code {
        case .quotaExceeded: self = .quotaExceeded
        case .networkUnavailable, .networkFailure: self = .network
        case .notAuthenticated: self = .notAuthenticated
        default: self = .other
        }
    }
}
