import SwiftUI

struct WelcomeView: View {
    @Environment(OnboardingStore.self) private var onboarding
    @Environment(CredentialsStore.self) private var credentials

    @State private var key = ""
    @State private var needsKey = false
    @State private var isInvalidFormat = false
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(spacing: 36) {
                header
                features
                if needsKey {
                    keyEntry
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 48)
            .padding(.bottom, 24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            continueButton
                .padding(.horizontal, 28)
                .padding(.bottom, 20)
                .frame(maxWidth: 560)
        }
        .interactiveDismissDisabled()
        .onAppear {
            needsKey = !credentials.isConfigured
            withAnimation(.smooth(duration: 0.6)) {
                appeared = true
            }
        }
    }

    private var header: some View {
        VStack(spacing: 16) {
            Image(systemName: "popcorn.fill")
                .font(.system(size: 64))
                .foregroundStyle(.linearGradient(colors: [.pink, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
                .symbolEffect(.bounce.up, options: .nonRepeating.speed(0.8), value: appeared)
                .accessibilityHidden(true)
            Text("Welcome to MovieFinder")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("welcome")
        }
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 24) {
            FeatureRow(
                index: 0,
                isVisible: appeared,
                reduceMotion: reduceMotion,
                systemImage: "flame",
                color: .orange,
                title: "Discover What's Trending",
                message: "Trending, popular and top rated movies, fresh every day."
            )
            FeatureRow(
                index: 1,
                isVisible: appeared,
                reduceMotion: reduceMotion,
                systemImage: "person.2",
                color: .blue,
                title: "Explore the Cast",
                message: "Tap any actor to see their biography and movies."
            )
            FeatureRow(
                index: 2,
                isVisible: appeared,
                reduceMotion: reduceMotion,
                systemImage: "heart",
                color: .pink,
                title: "Keep Your Favorites",
                message: "Save movies you love. They sync across your devices with iCloud."
            )
        }
    }

    private var keyEntry: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Connect to TMDB")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text("MovieFinder uses The Movie Database. Paste your free API key to get started.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            SecureField("API Key or Read Access Token", text: $key)
                .textContentType(.password)
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
                .autocorrectionDisabled()
                .padding(12)
                .background(.fill.tertiary, in: .rect(cornerRadius: 12))
                .onChange(of: key) {
                    isInvalidFormat = false
                    onboarding.clearKeyError()
                }
                .onSubmit(start)
                .accessibilityIdentifier("welcome.keyField")

            if let problem {
                Label {
                    Text(problem)
                } icon: {
                    Image(systemName: "exclamationmark.circle.fill")
                }
                .font(.footnote)
                .foregroundStyle(.red)
            }

            Link(destination: URL(string: "https://www.themoviedb.org/settings/api")!) {
                Label("Get a Free API Key", systemImage: "arrow.up.forward.app")
                    .font(.subheadline.weight(.semibold))
            }
        }
        .padding(18)
        .background(.fill.quinary, in: .rect(cornerRadius: 20))
    }

    private var problem: LocalizedStringResource? {
        if isInvalidFormat {
            return "That doesn't look like a valid key."
        }
        if case .failed(let error) = onboarding.keyCheck {
            return error.needsCredential ? "TMDB didn't accept this key. Check it and try again." : error.message
        }
        return nil
    }

    private var continueButton: some View {
        Button(action: start) {
            Group {
                if onboarding.keyCheck == .checking {
                    ProgressView()
                } else {
                    Text(needsKey ? "Connect and Continue" : "Continue")
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .glassProminentButtonStyle()
        .controlSize(.large)
        .disabled(onboarding.keyCheck == .checking || (needsKey && key.trimmingCharacters(in: .whitespaces).isEmpty))
        .accessibilityIdentifier("welcome.continue")
    }

    private func start() {
        guard needsKey else {
            finish()
            return
        }
        guard credentials.save(key) else {
            isInvalidFormat = true
            return
        }
        Task {
            if await onboarding.checkKey() {
                finish()
            } else if case .failed(let error) = onboarding.keyCheck, error.needsCredential {
                credentials.remove()
            }
        }
    }

    private func finish() {
        onboarding.completeWelcome()
        MovieTips.isWelcomeCompleted = true
    }
}

private struct FeatureRow: View {
    let index: Int
    let isVisible: Bool
    let reduceMotion: Bool
    let systemImage: String
    let color: Color
    let title: LocalizedStringResource
    let message: LocalizedStringResource

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            Image(systemName: systemImage)
                .font(.title)
                .foregroundStyle(color)
                .frame(width: 44)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible || reduceMotion ? 0 : 16)
        .animation(.smooth(duration: 0.5).delay(0.15 + Double(index) * 0.1), value: isVisible)
    }
}

#Preview(traits: .mockData) {
    WelcomeView()
}

#Preview("Missing Key", traits: .missingKey) {
    WelcomeView()
}
