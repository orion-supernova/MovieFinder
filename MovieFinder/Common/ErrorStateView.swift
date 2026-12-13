import SwiftUI

struct ErrorStateView: View {
    let error: TMDBError
    let retry: () async -> Void

    @Environment(\.presentAPIKeyEntry) private var presentAPIKeyEntry

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(error.title)
            } icon: {
                Image(systemName: error.systemImage)
            }
        } description: {
            Text(error.message)
        } actions: {
            if error.needsCredential {
                Button("Add API Key") {
                    presentAPIKeyEntry()
                }
                .glassProminentButtonStyle()
                .accessibilityIdentifier("addAPIKeyButton")
            } else {
                Button("Try Again") {
                    Task { await retry() }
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
