import SwiftUI

struct MovieDestinations: ViewModifier {
    @Namespace private var namespace

    func body(content: Content) -> some View {
        content
            .navigationDestination(for: Movie.self) { movie in
                MovieDetailView(movie: movie)
                    #if os(iOS)
                    .navigationTransition(.zoom(sourceID: movie.id, in: namespace))
                    #endif
            }
            .navigationDestination(for: CastMember.self) { member in
                PersonDetailView(member: member)
            }
            .environment(\.movieTransitionNamespace, namespace)
    }
}

struct MovieTransitionSource: ViewModifier {
    let id: Movie.ID
    @Environment(\.movieTransitionNamespace) private var namespace

    func body(content: Content) -> some View {
        #if os(iOS)
        if let namespace {
            content.matchedTransitionSource(id: id, in: namespace)
        } else {
            content
        }
        #else
        content
        #endif
    }
}

extension EnvironmentValues {
    @Entry var movieTransitionNamespace: Namespace.ID?
}

extension View {
    func movieDestinations() -> some View {
        modifier(MovieDestinations())
    }

    func movieTransitionSource(_ movie: Movie) -> some View {
        modifier(MovieTransitionSource(id: movie.id))
    }
}
