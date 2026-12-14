import SwiftUI

struct RatingLabel: View {
    let rating: Double

    var body: some View {
        Label {
            Text(rating, format: .number.precision(.fractionLength(1)))
                .monospacedDigit()
                .fixedSize()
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
    var accessibilitySummary: String {
        var parts: [String] = []
        if let releaseYear {
            parts.append(releaseYear.formatted(.number.grouping(.never)))
        }
        if hasRating {
            parts.append(String(localized: "Rated \(voteAverage, format: .number.precision(.fractionLength(1))) out of 10"))
        }
        return parts.formatted(.list(type: .and, width: .narrow))
    }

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
