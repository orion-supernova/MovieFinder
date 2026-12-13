import SwiftUI

struct RatingLabel: View {
    let rating: Double

    var body: some View {
        Label {
            Text(rating, format: .number.precision(.fractionLength(1)))
                .monospacedDigit()
        } icon: {
            Image(systemName: "star.fill")
                .foregroundStyle(.yellow)
        }
        .labelStyle(.compact)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Rated \(rating, format: .number.precision(.fractionLength(1))) out of 10"))
    }
}

struct CompactLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 3) {
            configuration.icon
                .imageScale(.small)
            configuration.title
        }
    }
}

extension LabelStyle where Self == CompactLabelStyle {
    static var compact: CompactLabelStyle { CompactLabelStyle() }
}

extension Movie {
    var metadataLine: String {
        [releaseYear.map(String.init), hasRating ? voteAverage.formatted(.number.precision(.fractionLength(1))) : nil]
            .compactMap(\.self)
            .joined(separator: " · ")
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    RatingLabel(rating: 8.4)
        .padding()
}
