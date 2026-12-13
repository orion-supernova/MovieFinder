import Foundation
import Security

nonisolated enum TMDBCredential: Equatable, Sendable {
    case apiKey(String)
    case readAccessToken(String)

    init?(_ rawValue: String?) {
        guard let value = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty,
              !value.hasPrefix("PASTE_"),
              !value.hasPrefix("$(")
        else { return nil }

        if value.hasPrefix("eyJ"), value.split(separator: ".").count == 3 {
            self = .readAccessToken(value)
        } else {
            self = .apiKey(value)
        }
    }

    var rawValue: String {
        switch self {
        case .apiKey(let value), .readAccessToken(let value): value
        }
    }
}

nonisolated protocol CredentialProviding: Sendable {
    func credential() -> TMDBCredential?
}

nonisolated protocol CredentialStoring: CredentialProviding {
    @discardableResult func save(_ value: String) -> Bool
    @discardableResult func delete() -> Bool
}

nonisolated final class InMemoryCredentialStore: CredentialStoring, @unchecked Sendable {
    private let lock = NSLock()
    private var value: String?

    init(_ value: String? = nil) {
        self.value = value
    }

    func credential() -> TMDBCredential? {
        lock.withLock { TMDBCredential(value) }
    }

    func save(_ value: String) -> Bool {
        lock.withLock { self.value = value }
        return true
    }

    func delete() -> Bool {
        lock.withLock { value = nil }
        return true
    }
}

nonisolated struct StaticCredentialProvider: CredentialProviding {
    let value: TMDBCredential?

    func credential() -> TMDBCredential? { value }
}

nonisolated struct EnvironmentCredentialProvider: CredentialProviding {
    var variable = "TMDB_API_KEY"

    func credential() -> TMDBCredential? {
        TMDBCredential(ProcessInfo.processInfo.environment[variable])
    }
}

nonisolated struct BundleCredentialProvider: CredentialProviding {
    var resource = "Secrets"
    var key = "TMDBAPIKey"

    func credential() -> TMDBCredential? {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        else { return nil }
        return TMDBCredential(plist[key] as? String)
    }
}

nonisolated struct KeychainCredentialStore: CredentialStoring {
    var service = "MovieFinder.TMDB"
    var account = "credential"

    func credential() -> TMDBCredential? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data
        else { return nil }
        return TMDBCredential(String(decoding: data, as: UTF8.self))
    }

    @discardableResult
    func save(_ value: String) -> Bool {
        delete()
        var attributes = baseQuery
        attributes[kSecValueData as String] = Data(value.utf8)
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        return SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess
    }

    @discardableResult
    func delete() -> Bool {
        let status = SecItemDelete(baseQuery as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrSynchronizable as String: kCFBooleanTrue as Any,
            kSecUseDataProtectionKeychain as String: true,
        ]
    }
}

nonisolated struct CredentialChain: CredentialProviding {
    let providers: [any CredentialProviding]

    func credential() -> TMDBCredential? {
        providers.lazy.compactMap { $0.credential() }.first
    }

    static let standard = CredentialChain(providers: [
        EnvironmentCredentialProvider(),
        KeychainCredentialStore(),
        BundleCredentialProvider(),
    ])
}
