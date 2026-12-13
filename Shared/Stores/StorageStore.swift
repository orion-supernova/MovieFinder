import Foundation
import Observation

@Observable
final class StorageStore {
    private(set) var usage: CacheUsage?
    private(set) var isClearing = false

    @ObservationIgnored private let manager: any CacheManaging

    init(manager: any CacheManaging) {
        self.manager = manager
    }

    func refresh() async {
        usage = await manager.usage()
    }

    func clear() async {
        isClearing = true
        defer { isClearing = false }
        await manager.clear()
        usage = await manager.usage()
    }
}
