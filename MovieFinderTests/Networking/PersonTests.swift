import Foundation
import Testing
@testable import MovieFinder

@Suite("People")
struct PersonTests {
    @Test func decodesPersonWithMovieCredits() throws {
        let json = """
        {
          "id": 287,
          "name": "Maya Linden",
          "biography": "Actor.",
          "birthday": "1984-04-12",
          "deathday": null,
          "place_of_birth": "Lisbon, Portugal",
          "profile_path": "/maya.jpg",
          "known_for_department": "Acting",
          "movie_credits": {
            "cast": [
              { "id": 1, "title": "Old", "release_date": "2001-01-01", "popularity": 2.0, "character": "Ana", "poster_path": "/a.jpg" },
              { "id": 2, "title": "New", "release_date": "2024-05-01", "popularity": 9.5, "character": "Iris", "poster_path": "/b.jpg" },
              { "id": 2, "title": "New", "release_date": "2024-05-01", "popularity": 9.5, "character": "Iris (voice)" },
              { "id": 3, "title": "Obscure", "release_date": "", "popularity": 1.0, "character": "" },
              { "id": 4, "title": "Undated", "release_date": "", "popularity": 1.0, "character": "", "poster_path": "/d.jpg" }
            ],
            "crew": []
          }
        }
        """
        let person = try JSONDecoder().decode(Person.self, from: Data(json.utf8))

        #expect(person.placeOfBirth == "Lisbon, Portugal")
        #expect(person.credits.map(\.id) == [1, 2, 3, 4])
        #expect(person.knownFor.first?.movie.title == "New")
        #expect(person.knownFor.first?.character == "Iris")
        #expect(person.filmography.map(\.id) == [2, 1, 4])
    }

    @Test func calculatesAge() throws {
        let birthday = try Date("1990-06-15", strategy: Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day())
        let today = try Date("2026-12-13", strategy: Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day())
        let person = Person(id: 1, name: "A", birthday: birthday)

        #expect(person.age(on: today) == 36)
        #expect(Person(id: 2, name: "B").age() == nil)
    }

    @Test func requestsMovieCredits() {
        let request = Endpoint.person(287).request(credential: .apiKey("k"), language: "en")
        #expect(request.url?.path() == "/3/person/287")
        #expect(request.queryItems["append_to_response"] == "movie_credits")
    }

    @Test func storeLoadsPeople() async {
        let store = PersonStore(peopleFrom: MockMovieService())
        let member = SampleData.detail.cast[0]

        await store.load(member.id)

        #expect(store.state(for: member.id).value?.name == member.name)
        #expect(store.state(for: member.id).value?.credits.isEmpty == false)
    }
}
