import SwiftUI

struct WatchSearchView: View {
    @Environment(SearchStore.self) private var search

    var body: some View {
        @Bindable var search = search

        NavigationStack {
            content
                .navigationTitle("Search")
                .navigationDestination(for: Movie.self) { movie in
                    WatchDetailView(movie: movie)
                }
        }
        .searchable(text: $search.query, prompt: "Movies")
    }

    @ViewBuilder
    private var content: some View {
        switch search.state {
        case .idle:
            WatchMessageView(
                title: "Find a Movie",
                message: "Tap the search field, then speak or scribble a title.",
                systemImage: "mic"
            )
        case .searching:
            ProgressView()
        case .results(let movies):
            List(movies) { movie in
                NavigationLink(value: movie) {
                    WatchMovieRow(movie: movie)
                }
            }
        case .empty:
            WatchMessageView(
                title: "No Results",
                message: "Check the spelling or try a new search.",
                systemImage: "magnifyingglass"
            )
        case .failed(let error):
            WatchMessageView(title: error.title, message: error.message, systemImage: error.systemImage)
        }
    }
}

#Preview(traits: .mockData) {
    WatchSearchView()
}
