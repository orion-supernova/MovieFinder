import SwiftUI

struct SettingsView: View {
    var showsDoneButton = true

    @Environment(CredentialsStore.self) private var credentials
    @Environment(StorageStore.self) private var storage
    @Environment(FavoritesStore.self) private var favorites
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(OnboardingStore.self) private var onboarding

    @State private var isConfirmingClear = false

    var body: some View {
        Form {
            Section("TMDB") {
                NavigationLink {
                    APIKeyView(showsCancelButton: false)
                } label: {
                    LabeledContent {
                        Text(credentials.isConfigured ? "Connected" : "Not Set")
                    } label: {
                        Label("API Key", systemImage: "key")
                    }
                }
                .accessibilityIdentifier("settings.apiKey")
            }

            Section {
                Button {
                    openURL(.languageSettings)
                } label: {
                    HStack {
                        Label {
                            Text("Language")
                                .foregroundStyle(.primary)
                        } icon: {
                            Image(systemName: "globe")
                        }
                        Spacer()
                        Text(Bundle.main.currentLanguageName)
                            .foregroundStyle(.secondary)
                        Image(systemName: "arrow.up.forward.app")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                            .accessibilityHidden(true)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens system settings")
                .accessibilityIdentifier("settings.language")

                Button {
                    onboarding.reset()
                    MovieTips.scheduleReset()
                    #if !os(macOS)
                    dismiss()
                    #endif
                } label: {
                    Label("Show Welcome and Tips Again", systemImage: "sparkles")
                }
                .accessibilityIdentifier("settings.resetOnboarding")
            } header: {
                Text("General")
            } footer: {
                Text("Choose a language just for this app in system settings. Tips come back the next time you open the app.")
            }

            Section {
                LabeledContent {
                    usageText(\.images)
                } label: {
                    Label("Images", systemImage: "photo.on.rectangle")
                }
                LabeledContent {
                    usageText(\.data)
                } label: {
                    Label("Movie Data", systemImage: "doc.text")
                }
                Button("Clear Cache", role: .destructive) {
                    isConfirmingClear = true
                }
                .disabled(storage.isClearing || storage.usage?.total == 0)
                .accessibilityIdentifier("settings.clearCache")
            } header: {
                Text("Storage")
            } footer: {
                Text("Posters and movie data are kept so they load instantly and work offline. They download again when needed.")
            }

            Section("Favorites") {
                LabeledContent {
                    Text(favorites.movies.count, format: .number)
                } label: {
                    Label("Saved Movies", systemImage: "heart")
                }
                Label {
                    Text(favorites.syncStatus.title)
                } icon: {
                    Image(systemName: favorites.syncStatus.systemImage)
                }
            }

            Section {
                NavigationLink {
                    ReportProblemView()
                } label: {
                    Label("Report a Problem", systemImage: "exclamationmark.bubble")
                }
                .accessibilityIdentifier("settings.reportProblem")
            } header: {
                Text("Support")
            }

            Section {
                LabeledContent("Version", value: Bundle.main.displayVersion)
                Link(destination: URL(string: "https://www.themoviedb.org")!) {
                    Label("The Movie Database", systemImage: "arrow.up.forward.app")
                }
            } header: {
                Text("About")
            } footer: {
                Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
        .toolbar {
            if showsDoneButton {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", role: .confirm) {
                        dismiss()
                    }
                }
            }
        }
        .confirmationDialog("Clear Cache?", isPresented: $isConfirmingClear, titleVisibility: .visible) {
            Button("Clear Cache", role: .destructive) {
                Task { await storage.clear() }
            }
        } message: {
            Text("Your favorites and API key are kept.")
        }
        .task {
            await storage.refresh()
        }
    }

    @ViewBuilder
    private func usageText(_ keyPath: KeyPath<CacheUsage, Int>) -> some View {
        if let usage = storage.usage {
            Text(Int64(usage[keyPath: keyPath]), format: .byteCount(style: .file))
                .contentTransition(.numericText())
                .accessibilityIdentifier("settings.usage")
        } else {
            ProgressView()
                .controlSize(.small)
        }
    }
}

extension URL {
    static var languageSettings: URL {
        #if os(macOS)
        URL(string: "x-apple.systempreferences:com.apple.Localization-Settings.extension")!
        #else
        URL(string: UIApplication.openSettingsURLString)!
        #endif
    }
}

extension Bundle {
    var currentLanguageName: String {
        let code = preferredLocalizations.first ?? "en"
        return Locale.current.localizedString(forLanguageCode: code)?.localizedCapitalized ?? code
    }

    var displayVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        SettingsView()
    }
}
