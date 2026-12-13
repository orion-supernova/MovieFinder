import SwiftUI
import TipKit

private struct TipHint: ViewModifier {
    let tip: (any AnimatedTip)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var plays = 0

    func body(content: Content) -> some View {
        let gesture = GestureMotion(tip?.motion)
        content
            .keyframeAnimator(initialValue: HintFrame(), trigger: plays) { view, frame in
                view
                    .offset(x: frame.x, y: frame.y)
                    .scaleEffect(frame.scale)
            } keyframes: { _ in
                KeyframeTrack(\.x) {
                    SpringKeyframe(gesture.nudge.width, duration: 0.45, spring: .snappy)
                    SpringKeyframe(0, duration: 0.7, spring: .bouncy)
                }
                KeyframeTrack(\.y) {
                    SpringKeyframe(gesture.nudge.height, duration: 0.45, spring: .snappy)
                    SpringKeyframe(0, duration: 0.7, spring: .bouncy)
                }
                KeyframeTrack(\.scale) {
                    SpringKeyframe(gesture.contentPress, duration: 0.2, spring: .snappy)
                    LinearKeyframe(gesture.contentPress, duration: gesture.hold)
                    SpringKeyframe(1, duration: 0.5, spring: .bouncy)
                }
            }
            .task(id: tip?.id) {
                guard let tip, !reduceMotion else { return }
                try? await Task.sleep(for: .seconds(1))
                for _ in 0..<3 {
                    guard !Task.isCancelled, tip.shouldDisplay else { return }
                    plays += 1
                    try? await Task.sleep(for: .seconds(2.6))
                }
            }
    }
}

private struct HintFrame {
    var x: CGFloat = 0
    var y: CGFloat = 0
    var scale: CGFloat = 1
}

private struct GestureMotion {
    var nudge = CGSize.zero
    var travel = CGSize.zero
    var contentPress: CGFloat = 1
    var fingerPress: CGFloat = 1
    var hold: Double = 0.01
    var fades = false

    init(_ motion: TipSymbolMotion?) {
        switch motion {
        case .swipe:
            nudge = CGSize(width: -48, height: 0)
            travel = CGSize(width: -22, height: 0)
            fades = true
        case .scroll:
            nudge = CGSize(width: 0, height: -36)
            travel = CGSize(width: 0, height: -18)
            fades = true
        case .tap:
            contentPress = 0.95
            fingerPress = 0.8
        case .hold:
            contentPress = 0.95
            fingerPress = 0.8
            hold = 0.8
        case nil:
            break
        }
    }
}

extension View {
    func tipHint(_ tip: (any AnimatedTip)?) -> some View {
        modifier(TipHint(tip: tip))
    }
}

struct AnimatedTipStyle: TipViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if let image = configuration.tip.image {
                TipSymbol(image: image, motion: (configuration.tip as? any AnimatedTip)?.motion)
                    .id(configuration.tip.id)
            }

            VStack(alignment: .leading, spacing: 4) {
                configuration.tip.title
                    .font(.headline)
                if let message = configuration.tip.message {
                    message
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                ForEach(configuration.actions) { action in
                    Button(action: action.handler) {
                        action.label()
                    }
                    .padding(.top, 4)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                configuration.tip.invalidate(reason: .tipClosed)
            } label: {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .padding(4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
        .padding(16)
    }
}

private struct TipSymbol: View {
    let image: Image
    let motion: TipSymbolMotion?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let gesture = GestureMotion(motion)
        let start = CGSize(width: -gesture.travel.width / 2, height: -gesture.travel.height / 2)
        let end = CGSize(width: gesture.travel.width / 2, height: gesture.travel.height / 2)

        image
            .font(.title)
            .foregroundStyle(.tint)
            .keyframeAnimator(initialValue: FingerFrame(offset: start), repeating: motion != nil && !reduceMotion) { view, frame in
                view
                    .offset(frame.offset)
                    .scaleEffect(frame.scale)
                    .opacity(frame.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.offset) {
                    LinearKeyframe(start, duration: 0.35)
                    CubicKeyframe(end, duration: 0.7)
                    LinearKeyframe(end, duration: 0.3 + gesture.hold)
                    LinearKeyframe(start, duration: 0.01)
                    LinearKeyframe(start, duration: 0.64)
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 1.05)
                    LinearKeyframe(gesture.fades ? 0 : 1, duration: 0.3 + gesture.hold)
                    LinearKeyframe(gesture.fades ? 0 : 1, duration: 0.01)
                    LinearKeyframe(1, duration: 0.64)
                }
                KeyframeTrack(\.scale) {
                    LinearKeyframe(1, duration: 0.35)
                    SpringKeyframe(gesture.fingerPress, duration: 0.2, spring: .snappy)
                    LinearKeyframe(gesture.fingerPress, duration: gesture.hold)
                    SpringKeyframe(1, duration: 0.45, spring: .bouncy)
                    LinearKeyframe(1, duration: 1)
                }
            }
            .frame(width: 44, height: 44)
            .accessibilityHidden(true)
    }
}

private struct FingerFrame {
    var offset: CGSize
    var scale: CGFloat = 1
    var opacity: Double = 1
}
