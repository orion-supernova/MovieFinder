import SwiftUI

extension CloudSyncState {
    var title: LocalizedStringResource {
        switch self {
        case .checking: "Checking iCloud…"
        case .on(_, let isSyncing): isSyncing ? "Syncing with iCloud…" : "Syncing with iCloud"
        case .notSignedIn: "iCloud Is Off"
        case .restricted: "iCloud Is Restricted"
        case .unavailable: "iCloud Is Unavailable"
        case .storageFull: "iCloud Storage Is Full"
        case .offline: "Waiting for Network"
        case .paused: "Sync Paused"
        case .deviceOnly: "Saved on This Device"
        case .notSaved: "Not Saved"
        }
    }

    var message: LocalizedStringResource? {
        switch self {
        case .checking, .on: nil
        case .notSignedIn: "Sign in to iCloud to sync favorites across your devices. Until then, they're saved on this device."
        case .restricted: "iCloud is limited on this device, so favorites are saved here only."
        case .unavailable: "Your Apple Account needs attention. Check iCloud in Settings. Until then, favorites are saved on this device."
        case .storageFull: "Free up iCloud storage to keep syncing. New favorites are saved on this device until then."
        case .offline: "Favorites sync when you're back online."
        case .paused: "Something went wrong while syncing. Your favorites are safe on this device."
        case .deviceOnly: "This version of the app doesn't sync with iCloud."
        case .notSaved: "Favorites can't be saved right now and will be gone when you quit."
        }
    }

    var systemImage: String {
        switch self {
        case .checking: "icloud"
        case .on(_, let isSyncing): isSyncing ? "arrow.clockwise.icloud" : "checkmark.icloud"
        case .notSignedIn, .restricted, .offline: "icloud.slash"
        case .unavailable, .storageFull, .paused: "exclamationmark.icloud"
        case .deviceOnly: "internaldrive"
        case .notSaved: "exclamationmark.triangle"
        }
    }

    var actions: [Action] {
        switch self {
        case .unavailable: [.openSettings, .retry]
        case .paused: [.retry]
        case .notSignedIn, .storageFull: [.openSettings]
        default: []
        }
    }

    var isSyncing: Bool {
        if case .on(_, true) = self { true } else { false }
    }

    var needsAttention: Bool {
        switch self {
        case .checking, .on: false
        default: true
        }
    }

    var isWarning: Bool {
        switch self {
        case .storageFull, .paused, .notSaved: true
        default: false
        }
    }
}

struct CloudSyncStatusView: View {
    @Environment(CloudSyncStore.self) private var sync
    @Environment(\.openURL) private var openURL

    var body: some View {
        let state = sync.state

        VStack(alignment: .leading, spacing: 8) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .foregroundStyle(.primary)
                    detail(for: state)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: state.systemImage)
                    .foregroundStyle(state.isWarning ? AnyShapeStyle(.orange) : AnyShapeStyle(.tint))
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.rotate.byLayer, isActive: state.isSyncing)
            }
            .accessibilityElement(children: .combine)

            let buttons = state.actions.compactMap(button(for:))
            if !buttons.isEmpty {
                HStack(spacing: 16) {
                    ForEach(buttons.indices, id: \.self) { index in
                        buttons[index]
                    }
                }
                .buttonStyle(.borderless)
            }
        }
        .accessibilityIdentifier("syncStatus")
    }

    @ViewBuilder
    private func detail(for state: CloudSyncState) -> some View {
        if let message = state.message {
            Text(message)
        } else if case .on(let lastSync?, let isSyncing) = state, !isSyncing {
            TimelineView(.everyMinute) { context in
                Text("Last synced \(lastSync.formatted(.relative(presentation: .named, unitsStyle: .wide)))")
            }
        } else if case .on = state {
            Text("Favorites stay up to date on all your devices.")
        }
    }

    private func button(for action: CloudSyncState.Action) -> Button<Label<Text, Image>>? {
        switch action {
        case .retry:
            return Button {
                sync.retry()
            } label: {
                Label("Try Again", systemImage: "arrow.clockwise")
            }
        case .openSettings:
            guard let url = Self.settingsURL else { return nil }
            return Button {
                openURL(url)
            } label: {
                Label("Open Settings", systemImage: "gear")
            }
        }
    }

    private static var settingsURL: URL? {
        #if os(macOS)
        URL(string: "x-apple.systempreferences:com.apple.systempreferences.AppleIDSettings")
        #elseif os(iOS) || os(visionOS)
        URL(string: UIApplication.openSettingsURLString)
        #else
        nil
        #endif
    }
}

#Preview(traits: .mockData) {
    List {
        CloudSyncStatusView()
    }
}
