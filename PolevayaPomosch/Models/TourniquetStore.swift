import Foundation
import Observation

@Observable
final class TourniquetStore {
    private(set) var startedAt: Date?
    private(set) var site: String = ""

    private let defaults = UserDefaults.standard
    private let startKey = "tourniquet.start"
    private let siteKey = "tourniquet.site"

    init() {
        if let date = defaults.object(forKey: startKey) as? Date {
            startedAt = date
            site = defaults.string(forKey: siteKey) ?? ""
        }
    }

    var isRunning: Bool {
        startedAt != nil
    }

    func start(site: String) {
        let now = Date()
        self.site = site
        startedAt = now
        defaults.set(now, forKey: startKey)
        defaults.set(site, forKey: siteKey)
    }

    func stop() {
        startedAt = nil
        site = ""
        defaults.removeObject(forKey: startKey)
        defaults.removeObject(forKey: siteKey)
    }
}
