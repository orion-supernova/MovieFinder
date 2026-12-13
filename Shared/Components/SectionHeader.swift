import SwiftUI

struct SectionHeader: View {
    let title: LocalizedStringResource

    init(_ title: LocalizedStringResource) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.sectionTitle)
            .accessibilityAddTraits(.isHeader)
    }
}

struct PageTitle: View {
    let title: LocalizedStringResource

    init(_ title: LocalizedStringResource) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.largeTitle.bold())
            .accessibilityAddTraits(.isHeader)
    }
}

extension Font {
    static var sectionTitle: Font {
        #if os(macOS)
        .title2.bold()
        #elseif os(watchOS)
        .headline
        #else
        .title3.bold()
        #endif
    }
}

extension View {
    func hidesToolbarTitleOnMac() -> some View {
        #if os(macOS)
        self.toolbar(removing: .title)
        #else
        self
        #endif
    }
}
