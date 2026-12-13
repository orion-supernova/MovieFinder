import Foundation

nonisolated enum TMDBImage {
    enum Size: String, Sendable {
        case thumbnail = "w185"
        case poster = "w500"
        case backdrop = "w1280"
        case profile = "w276_and_h350_face"
        case original
    }

    static func url(for path: String?, size: Size) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/\(size.rawValue)\(path)")
    }
}
