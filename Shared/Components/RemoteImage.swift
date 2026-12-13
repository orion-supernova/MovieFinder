import SwiftUI

struct RemoteImage<Placeholder: View>: View {
    let url: URL?
    var maxPixelSize = 600
    @ViewBuilder var placeholder: Placeholder

    @Environment(\.imageLoader) private var loader
    @State private var image: CGImage?
    @State private var loadedURL: URL?

    var body: some View {
        placeholder
            .overlay {
                if let image, loadedURL == url {
                    Image(decorative: image, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }
            }
            .clipped()
            .task(id: url) {
            await load()
        }
    }

    private func load() async {
        guard let url else {
            image = nil
            return
        }
        guard loadedURL != url else { return }
        do {
            let loaded = try await loader.image(for: url, maxPixelSize: maxPixelSize)
            withAnimation(.easeOut(duration: 0.25)) {
                image = loaded
                loadedURL = url
            }
        } catch {
            image = nil
        }
    }
}
