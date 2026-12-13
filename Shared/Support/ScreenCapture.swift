import Foundation
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

protocol ScreenCapturing {
    func captureKeyWindow() -> Data?
}

struct SystemScreenCapture: ScreenCapturing {
    var compressionQuality: CGFloat = 0.7

    func captureKeyWindow() -> Data? {
        #if os(iOS)
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        guard let window else { return nil }
        let renderer = UIGraphicsImageRenderer(bounds: window.bounds)
        let image = renderer.image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: false)
        }
        return image.jpegData(compressionQuality: compressionQuality)
        #elseif os(macOS)
        guard let view = (NSApp.mainWindow ?? NSApp.keyWindow)?.contentView,
              let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds)
        else { return nil }
        view.cacheDisplay(in: view.bounds, to: bitmap)
        return bitmap.representation(using: .jpeg, properties: [.compressionFactor: compressionQuality])
        #else
        return nil
        #endif
    }
}

struct StubScreenCapture: ScreenCapturing {
    var data: Data?

    func captureKeyWindow() -> Data? {
        data
    }
}
