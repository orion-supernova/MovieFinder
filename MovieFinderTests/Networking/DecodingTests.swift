import Foundation
import Testing
@testable import MovieFinder

@Suite("Decoding")
struct DecodingTests {
    @Test func decodesMoviePage() throws {
        let json = """
        {
          "page": 1,
          "total_pages": 3,
          "total_results": 60,
          "results": [
            {
              "id": 42,
              "title": "Northbound",
              "overview": "A journey.",
              "poster_path": "/poster.jpg",
              "backdrop_path": null,
              "release_date": "2025-11-02",
              "vote_average": 8.1,
              "vote_count": 1200,
              "genre_ids": [12, 18]
            }
          ]
        }
        """
        let page = try JSONDecoder().decode(Page<Movie>.self, from: Data(json.utf8))

        #expect(page.hasMore)
        #expect(page.results.count == 1)
        let movie = try #require(page.results.first)
        #expect(movie.id == 42)
        #expect(movie.posterPath == "/poster.jpg")
        #expect(movie.backdropPath == nil)
        #expect(movie.releaseYear == 2025)
        #expect(movie.genreIDs == [12, 18])
        #expect(movie.hasRating)
    }

    @Test func toleratesMissingAndEmptyFields() throws {
        let json = #"{ "id": 7, "title": "Untitled", "release_date": "" }"#
        let movie = try JSONDecoder().decode(Movie.self, from: Data(json.utf8))

        #expect(movie.overview.isEmpty)
        #expect(movie.releaseDate == nil)
        #expect(movie.voteAverage == 0)
        #expect(!movie.hasRating)
    }

    @Test func decodesDetailWithAppendedResponses() throws {
        let json = """
        {
          "id": 1,
          "title": "The Quiet Orbit",
          "tagline": "Some signals are worth following.",
          "runtime": 0,
          "genres": [{ "id": 878, "name": "Science Fiction" }],
          "credits": { "cast": [{ "id": 5, "name": "Maya Linden", "character": "Iris", "profile_path": null }] },
          "videos": { "results": [
            { "id": "a", "key": "teaser", "name": "Teaser", "site": "YouTube", "type": "Teaser", "official": true },
            { "id": "b", "key": "trailer", "name": "Trailer", "site": "YouTube", "type": "Trailer", "official": true }
          ] },
          "similar": { "page": 1, "results": [{ "id": 2, "title": "Paper Lanterns" }], "total_pages": 1, "total_results": 1 }
        }
        """
        let detail = try JSONDecoder().decode(MovieDetail.self, from: Data(json.utf8))

        #expect(detail.runtime == nil)
        #expect(detail.genres.map(\.name) == ["Science Fiction"])
        #expect(detail.cast.first?.name == "Maya Linden")
        #expect(detail.trailer?.key == "trailer")
        #expect(detail.trailer?.url?.absoluteString == "https://www.youtube.com/watch?v=trailer")
        #expect(detail.similar.map(\.id) == [2])
        #expect(detail.movie.genreIDs == [878])
    }

    @Test func buildsImageURLs() {
        #expect(TMDBImage.url(for: "/a.jpg", size: .poster)?.absoluteString == "https://image.tmdb.org/t/p/w500/a.jpg")
        #expect(TMDBImage.url(for: nil, size: .poster) == nil)
        #expect(TMDBImage.url(for: "", size: .backdrop) == nil)
    }
}
