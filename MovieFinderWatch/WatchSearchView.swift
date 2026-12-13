import SwiftUI

struct WatchSearchView: View {
    @Environment(SearchStore.self) private var search

    var body: some View {
        content
            .navigationTitle(search.submittedQuery.isEmpty ? Text("Search") : Text(verbatim: search.submittedQuery))
            .toolbar {
                if search.state != .idle {
                    ToolbarItem(placement: .topBarTrailing) {
                        searchLink {
                            Image(systemName: "magnifyingglass")
                        }
                        .accessibilityLabel("Search")
                    }
                }
            }
            #if DEBUG
            .task {
                if let query = UserDefaults.standard.string(forKey: "search-query"), search.query.isEmpty {
                    search.query = query
                }
            }
            #endif
    }

    @ViewBuilder
    private var content: some View {
        switch search.state {
        case .idle:
            ScrollView {
                VStack(spacing: 12) {
                    searchLink {
                        Label {
                            Text("Search Movies")
                        } icon: {
                            Image(systemName: "mic.fill")
                                .symbolEffect(.breathe)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)

                    Text("Speak or scribble a title.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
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

    private func searchLink(@ViewBuilder label: () -> some View) -> some View {
        TextFieldLink(prompt: Text("Movies"), label: label) { text in
            search.query = text
        }
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        WatchSearchView()
    }
}
