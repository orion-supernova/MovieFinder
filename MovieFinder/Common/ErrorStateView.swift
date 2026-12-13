import SwiftUI

struct ErrorStateView: View {
    let error: TMDBError
    let retry: () async -> Void

    @Environment(\.presentSheet) private var presentSheet
    @State private var attempts = 0

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(error.title)
            } icon: {
                Image(systemName: error.systemImage)
                    .symbolEffect(.wiggle, value: attempts)
            }
        } description: {
            Text(error.message)
        } actions: {
            if error.needsCredential {
                Button("Add API Key") {
                    presentSheet(.apiKey)
                }
                .glassProminentButtonStyle()
                .accessibilityIdentifier("addAPIKeyButton")
            } else {
                Button {
                    attempts += 1
                    Task { await retry() }
                } label: {
                    Label("Try Again", systemImage: "arrow.clockwise")
                        .symbolEffect(.rotate, value: attempts)
                }
                .glassButtonStyle()
            }
        }
    }
}

#Preview {
    ErrorStateView(error: .offline) {}
}

#Preview("Missing Key") {
    ErrorStateView(error: .missingCredential) {}
}
