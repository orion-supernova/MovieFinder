import Foundation

nonisolated struct ProblemReport: Equatable, Sendable {
    enum Category: String, CaseIterable, Identifiable, Sendable {
        case bug
        case movieInfo
        case idea

        var id: Self { self }

        var title: LocalizedStringResource {
            switch self {
            case .bug: "Something Isn't Working"
            case .movieInfo: "Wrong Movie Info"
            case .idea: "Idea or Suggestion"
            }
        }

        var systemImage: String {
            switch self {
            case .bug: "ladybug"
            case .movieInfo: "film"
            case .idea: "lightbulb"
            }
        }

        var subjectTag: String {
            switch self {
            case .bug: "Bug"
            case .movieInfo: "Movie Info"
            case .idea: "Idea"
            }
        }
    }

    var category: Category = .bug
    var message = ""
    var includesScreenshot = true

    var canSend: Bool {
        !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func subject(appName: String = "MovieFinder") -> String {
        "\(appName) – \(category.subjectTag)"
    }

    func body(diagnostics: Diagnostics) -> String {
        """
        \(message.trimmingCharacters(in: .whitespacesAndNewlines))

        —
        \(diagnostics.summary)
        """
    }

    func mailtoURL(to recipient: String, diagnostics: Diagnostics) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = recipient
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject()),
            URLQueryItem(name: "body", value: body(diagnostics: diagnostics)),
        ]
        return components.url
    }
}

nonisolated struct Diagnostics: Equatable, Sendable {
    var appVersion: String
    var system: String
    var device: String
    var language: String
    var sync: String

    var rows: [(label: LocalizedStringResource, value: String)] {
        [
            ("App Version", appVersion),
            ("System", system),
            ("Device", device),
            ("Language", language),
            ("Favorites Sync", sync),
        ]
    }

    var summary: String {
        """
        App: \(appVersion)
        System: \(system)
        Device: \(device)
        Language: \(language)
        Sync: \(sync)
        """
    }

    static func current(sync: String, bundle: Bundle = .main, process: ProcessInfo = .processInfo) -> Diagnostics {
        let version = bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = bundle.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        let os = process.operatingSystemVersion
        return Diagnostics(
            appVersion: "\(version) (\(build))",
            system: "\(platformName) \(os.majorVersion).\(os.minorVersion).\(os.patchVersion)",
            device: hardwareModel,
            language: bundle.preferredLocalizations.first ?? "en",
            sync: sync
        )
    }

    private static var platformName: String {
        #if os(macOS)
        "macOS"
        #elseif os(visionOS)
        "visionOS"
        #elseif os(watchOS)
        "watchOS"
        #else
        "iOS"
        #endif
    }

    private static var hardwareModel: String {
        let environment = ProcessInfo.processInfo.environment
        if let simulated = environment["SIMULATOR_MODEL_IDENTIFIER"] {
            return DeviceModel.describe(simulated, simulatorName: environment["SIMULATOR_DEVICE_NAME"])
        }
        #if os(macOS)
        let key = "hw.model"
        #else
        let key = "hw.machine"
        #endif
        var size = 0
        sysctlbyname(key, nil, &size, nil, 0)
        var value = [CChar](repeating: 0, count: size)
        sysctlbyname(key, &value, &size, nil, 0)
        return DeviceModel.describe(String(decoding: value.prefix { $0 != 0 }.map(UInt8.init), as: UTF8.self))
    }
}
