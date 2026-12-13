import SwiftUI
import TipKit

enum TipHintStyle {
    case swipe
    case press
}

private struct TipHint<T: Tip>: ViewModifier {
    let tip: T?
    let style: TipHintStyle

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var plays = 0

    func body(content: Content) -> some View {
        content
            .keyframeAnimator(initialValue: HintFrame(), trigger: plays) { view, frame in
                view
                    .offset(x: frame.offset)
                    .scaleEffect(frame.scale)
            } keyframes: { _ in
                KeyframeTrack(\.offset) {
                    SpringKeyframe(style == .swipe ? -48 : 0, duration: 0.45, spring: .snappy)
                    SpringKeyframe(0, duration: 0.7, spring: .bouncy)
                }
                KeyframeTrack(\.scale) {
                    SpringKeyframe(style == .press ? 0.94 : 1, duration: 0.3, spring: .snappy)
                    SpringKeyframe(1, duration: 0.5, spring: .bouncy)
                }
            }
            .task(id: tip?.id) {
                guard let tip, !reduceMotion else { return }
                for await shouldDisplay in tip.shouldDisplayUpdates where shouldDisplay {
                    for _ in 0..<3 {
                        try? await Task.sleep(for: .seconds(1.4))
                        guard !Task.isCancelled, tip.shouldDisplay else { break }
                        plays += 1
                        try? await Task.sleep(for: .seconds(1.6))
                    }
                }
            }
    }
}

private struct HintFrame {
    var offset: CGFloat = 0
    var scale: CGFloat = 1
}

extension View {
    func tipHint<T: Tip>(_ tip: T?, style: TipHintStyle) -> some View {
        modifier(TipHint(tip: tip, style: style))
    }
}
