import SwiftUI

struct MockDataPreview: PreviewModifier {
    static func makeSharedContext() async throws -> AppModel {
        AppModel(dependencies: .preview)
    }

    func body(content: Content, context: AppModel) -> some View {
        content.environment(context)
    }
}

struct MissingKeyPreview: PreviewModifier {
    static func makeSharedContext() async throws -> AppModel {
        AppModel(dependencies: .mock(service: MockMovieService(failure: .missingCredential), credential: nil))
    }

    func body(content: Content, context: AppModel) -> some View {
        content.environment(context)
    }
}

extension PreviewTrait where T == Preview.ViewTraits {
    @MainActor static var mockData: Self { .modifier(MockDataPreview()) }
    @MainActor static var missingKey: Self { .modifier(MissingKeyPreview()) }
}
