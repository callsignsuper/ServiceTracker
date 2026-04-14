import Foundation
import SwiftData

/// Shared SwiftData container accessible from both the main app and widget extension
/// via the App Group container.
enum SharedModelContainer {
    static let appGroupID = "group.com.servicetrack.shared"

    static let schema = Schema([
        Household.self,
        HouseholdMember.self,
        Asset.self,
        ServiceTask.self,
        ServiceRecord.self,
        HouseholdEvent.self,
        Document.self
    ])

    /// Creates a ModelContainer backed by the shared App Group store.
    /// Falls back to an in-memory store if the App Group container isn't available
    /// (e.g., simulator without entitlement).
    static func create(cloudKit: Bool = true) -> ModelContainer {
        if let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) {
            let storeURL = groupURL.appending(path: "ServiceTrack.store")
            let config = ModelConfiguration(
                schema: schema,
                url: storeURL,
                cloudKitDatabase: cloudKit ? .automatic : .none
            )
            if let container = try? ModelContainer(for: schema, configurations: [config]) {
                return container
            }
        }

        // Fallback: in-memory store (dev / simulator without App Group)
        let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try! ModelContainer(for: schema, configurations: [fallback])
    }
}
