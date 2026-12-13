import SwiftUI
import TipKit

nonisolated enum MovieTips {
    @Parameter static var isWelcomeCompleted: Bool = false

    static let movieOpened = Tips.Event(id: "movieOpened")

    static func configure(arguments: [String] = ProcessInfo.processInfo.arguments) {
        if arguments.contains("-hide-tips") || (arguments.contains("-ui-testing") && !arguments.contains("-show-tips")) {
            Tips.hideAllTipsForTesting()
        }
        if UserDefaults.standard.bool(forKey: resetPendingKey) {
            try? Tips.resetDatastore()
            UserDefaults.standard.removeObject(forKey: resetPendingKey)
        }
        try? Tips.configure([.displayFrequency(.immediate)])
    }

    static func scheduleReset() {
        UserDefaults.standard.set(true, forKey: resetPendingKey)
        isWelcomeCompleted = false
    }

    private static let resetPendingKey = "tips.resetPending"
}

nonisolated enum TipSymbolMotion: Sendable {
    case swipe
    case scroll
    case tap
    case hold
}

nonisolated protocol AnimatedTip: Tip {
    var motion: TipSymbolMotion { get }
}

struct HeroSwipeTip: AnimatedTip {
    var title: Text { Text("Swipe for More") }
    var message: Text? { Text("Swipe sideways through today's biggest movies.") }
    var image: Image? { Image(systemName: "hand.point.up.left") }
    var motion: TipSymbolMotion { .swipe }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
    }
}

struct ScrollTip: AnimatedTip {
    var title: Text { Text("Scroll for More") }
    var message: Text? { Text("Scroll down to keep discovering. More movies load as you go.") }
    var image: Image? { Image(systemName: "hand.point.up") }
    var motion: TipSymbolMotion { .scroll }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
    }
}

struct OpenMovieTip: AnimatedTip {
    var title: Text { Text("Tap for Details") }
    var message: Text? { Text("Tap any poster to see the story, cast and trailer.") }
    var image: Image? { Image(systemName: "hand.tap") }
    var motion: TipSymbolMotion { .tap }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
    }
}

struct CastTip: AnimatedTip {
    var title: Text { Text("Meet the Cast") }
    var message: Text? { Text("Tap anyone in the cast to see their biography and movies.") }
    var image: Image? { Image(systemName: "hand.tap") }
    var motion: TipSymbolMotion { .tap }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
        #Rule(MovieTips.movieOpened) { $0.donations.count >= 1 }
    }
}

struct FavoriteHoldTip: AnimatedTip {
    var title: Text { Text("Quick Favorites") }
    var message: Text? { Text("Touch and hold any poster to add it to your favorites.") }
    var image: Image? { Image(systemName: "hand.tap") }
    var motion: TipSymbolMotion { .hold }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
        #Rule(MovieTips.movieOpened) { $0.donations.count >= 2 }
    }
}
