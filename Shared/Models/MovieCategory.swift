import Foundation

nonisolated enum MovieCategory: String, CaseIterable, Identifiable, Hashable, Sendable {
    case trending
    case popular
    case topRated

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .trending: "Trending"
        case .popular: "Popular"
        case .topRated: "Top Rated"
        }
    }

    var systemImage: String {
        switch self {
        case .trending: "flame"
        case .popular: "heart.text.square"
        case .topRated: "star"
        }
    }

    var subtitle: LocalizedStringResource {
        switch self {
        case .trending: "What everyone is watching today"
        case .popular: "Crowd favorites right now"
        case .topRated: "The highest rated films of all time"
        }
    }
}
