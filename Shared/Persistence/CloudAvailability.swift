import Foundation
import Security

struct CloudAvailability {
    let canSync: (_ containerIdentifier: String) -> Bool

    static let system = CloudAvailability { identifier in
        FileManager.default.ubiquityIdentityToken != nil && hasCloudKitEntitlement(for: identifier)
    }

    static let available = CloudAvailability { _ in true }
    static let unavailable = CloudAvailability { _ in false }

    private static func hasCloudKitEntitlement(for identifier: String) -> Bool {
        #if os(macOS)
        guard let task = SecTaskCreateFromSelf(nil) else { return false }
        let services = SecTaskCopyValueForEntitlement(task, "com.apple.developer.icloud-services" as CFString, nil) as? [String]
        let containers = SecTaskCopyValueForEntitlement(task, "com.apple.developer.icloud-container-identifiers" as CFString, nil) as? [String]
        return services?.contains("CloudKit") == true && containers?.contains(identifier) == true
        #else
        return true
        #endif
    }
}
