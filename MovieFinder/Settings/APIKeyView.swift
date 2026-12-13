import SwiftUI

struct APIKeyView: View {
    @Environment(CredentialsStore.self) private var credentials
    @Environment(\.dismiss) private var dismiss

    @State private var key = ""
    @State private var isInvalid = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("API Key or Read Access Token", text: $key)
                        .textContentType(.password)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                        .autocorrectionDisabled()
                        .onSubmit(save)
                        .accessibilityIdentifier("apiKeyField")
                } header: {
                    Text("TMDB")
                } footer: {
                    if isInvalid {
                        Text("That doesn't look like a valid key.")
                            .foregroundStyle(.red)
                    } else {
                        Text("Your key is stored in the Keychain and never leaves your devices.")
                    }
                }

                Section {
                    Link(destination: URL(string: "https://www.themoviedb.org/settings/api")!) {
                        Label("Get a Free API Key", systemImage: "arrow.up.forward.app")
                    }
                }

                if credentials.isUsingStoredKey {
                    Section {
                        Button("Remove Saved Key", role: .destructive) {
                            credentials.remove()
                        }
                    }
                }

                Section {
                    Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .navigationTitle("API Key")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", role: .confirm, action: save)
                        .disabled(key.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        if credentials.save(key) {
            dismiss()
        } else {
            withAnimation {
                isInvalid = true
            }
        }
    }
}

#Preview(traits: .missingKey) {
    APIKeyView()
}
