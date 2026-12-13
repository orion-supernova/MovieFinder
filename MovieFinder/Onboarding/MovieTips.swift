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

struct HeroSwipeTip: Tip {
    var title: Text { Text("Swipe for More") }
    var message: Text? { Text("Swipe sideways through today's biggest movies.") }
    var image: Image? { Image(systemName: "hand.draw") }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
    }
}

struct CastTip: Tip {
    var title: Text { Text("Meet the Cast") }
    var message: Text? { Text("Tap anyone in the cast to see their biography and movies.") }
    var image: Image? { Image(systemName: "person.2") }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
    }
}

struct FavoriteHoldTip: Tip {
    var title: Text { Text("Quick Favorites") }
    var message: Text? { Text("Touch and hold any poster to add it to your favorites.") }
    var image: Image? { Image(systemName: "heart") }

    var rules: [Rule] {
        #Rule(MovieTips.$isWelcomeCompleted) { $0 }
        #Rule(MovieTips.movieOpened) { $0.donations.count >= 2 }
    }
}
