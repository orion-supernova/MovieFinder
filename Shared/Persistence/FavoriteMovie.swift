import Foundation
import SwiftData

@Model
final class FavoriteMovie {
    var movieID: Int = 0
    var title: String = ""
    var overview: String = ""
    var posterPath: String?
    var backdropPath: String?
    var releaseDate: Date?
    var voteAverage: Double = 0
    var voteCount: Int = 0
    var genreIDs: [Int] = []
    var addedAt: Date = Date.now

    init(movie: Movie, addedAt: Date = .now) {
        movieID = movie.id
        title = movie.title
        overview = movie.overview
        posterPath = movie.posterPath
        backdropPath = movie.backdropPath
        releaseDate = movie.releaseDate
        voteAverage = movie.voteAverage
        voteCount = movie.voteCount
        genreIDs = movie.genreIDs
        self.addedAt = addedAt
    }

    var movie: Movie {
        Movie(
            id: movieID,
            title: title,
            overview: overview,
            posterPath: posterPath,
            backdropPath: backdropPath,
            releaseDate: releaseDate,
            voteAverage: voteAverage,
            voteCount: voteCount,
            genreIDs: genreIDs
        )
    }
}
