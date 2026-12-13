import Foundation

nonisolated enum TMDBError: Error, Equatable, Sendable {
    case missingCredential
    case unauthorized
    case notFound
    case rateLimited
    case offline
    case server(statusCode: Int)
    case decoding
    case network

    init(_ error: any Error) {
        switch error {
        case let error as TMDBError:
            self = error
        case let error as URLError where [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed].contains(error.code):
            self = .offline
        case is DecodingError:
            self = .decoding
        default:
            self = .network
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .missingCredential: "Connect to TMDB"
        case .unauthorized: "Invalid API Key"
        case .notFound: "Not Found"
        case .rateLimited: "Slow Down"
        case .offline: "You're Offline"
        case .server, .decoding, .network: "Something Went Wrong"
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .missingCredential: "Add your TMDB API key to start browsing movies."
        case .unauthorized: "TMDB didn't accept your API key. Check it and try again."
        case .notFound: "This movie isn't available anymore."
        case .rateLimited: "Too many requests. Try again in a moment."
        case .offline: "Check your internet connection and try again."
        case .server: "TMDB is having trouble right now. Try again later."
        case .decoding: "The response from TMDB couldn't be read."
        case .network: "The request couldn't be completed. Try again."
        }
    }

    var systemImage: String {
        switch self {
        case .missingCredential, .unauthorized: "key"
        case .notFound: "film"
        case .rateLimited: "hourglass"
        case .offline: "wifi.slash"
        case .server, .decoding, .network: "exclamationmark.triangle"
        }
    }

    var needsCredential: Bool {
        self == .missingCredential || self == .unauthorized
    }
}
