import Foundation
#if canImport(CloudKit)
import CloudKit
#endif

/// Placeholder CloudKit service.
///
/// SwiftData provides automatic CloudKit sync when the ModelContainer is
/// configured with a cloudKitDatabase option — we rely on that for the
/// private database path.
///
/// Family sharing via CKShare is exposed here as a simple surface so future
/// versions can add share-creation and invite flows without leaking CloudKit
/// types throughout the app. For MVP, we scaffold the entry points.
@MainActor
final class CloudKitService {
    static let shared = CloudKitService()
    private init() {}

    /// Whether CloudKit is available on this device/simulator.
    var isAvailable: Bool {
        #if canImport(CloudKit)
        return true
        #else
        return false
        #endif
    }

    /// For MVP we don't drive the share flow directly — it's a v1.1 feature
    /// surfaced here for clean separation. This method is a placeholder so
    /// the rest of the app can call into the "family sharing" concept without
    /// knowing about CloudKit implementation details.
    func inviteFamilyMember() async -> Bool {
        // v1.1: open UICloudSharingController with a CKShare backing the
        // household record zone. For MVP we no-op and return false so UI
        // can display "coming soon."
        return false
    }
}
