import SwiftUI

struct ExpandableText: View {
    let text: String
    var lineLimit = 5

    @State private var isExpanded = false
    @State private var fullHeight: CGFloat = 0
    @State private var visibleHeight: CGFloat = 0

    private var showsToggle: Bool {
        isExpanded || fullHeight > visibleHeight + 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text)
                .lineLimit(isExpanded ? nil : lineLimit)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { visibleHeight = $0 }
                .background {
                    Text(text)
                        .fixedSize(horizontal: false, vertical: true)
                        .hidden()
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { fullHeight = $0 }
                }

            if showsToggle {
                Button(isExpanded ? "Show Less" : "Show More") {
                    withAnimation(.snappy) {
                        isExpanded.toggle()
                    }
                }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.borderless)
                .accessibilityIdentifier("expandText")
            }
        }
    }
}

#Preview {
    ExpandableText(text: String(repeating: "A long biography that keeps going and going. ", count: 20))
        .padding()
}
