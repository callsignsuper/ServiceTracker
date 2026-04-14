import Foundation
import SwiftData

enum HouseholdEventType: String, Codable, CaseIterable {
    case taskCreated
    case taskAssigned
    case taskClaimed
    case taskCompleted
    case taskSnoozed
    case serviceLogged
    case assetAdded
    case reminderDue
    case systemMessage

    var systemImage: String {
        switch self {
        case .taskCreated: return "plus.circle.fill"
        case .taskAssigned: return "person.fill.badge.plus"
        case .taskClaimed: return "hand.raised.fill"
        case .taskCompleted: return "checkmark.circle.fill"
        case .taskSnoozed: return "moon.zzz.fill"
        case .serviceLogged: return "wrench.and.screwdriver.fill"
        case .assetAdded: return "star.circle.fill"
        case .reminderDue: return "bell.fill"
        case .systemMessage: return "info.circle.fill"
        }
    }
}

@Model
final class HouseholdEvent {
    var id: UUID = UUID()
    var type: HouseholdEventType = HouseholdEventType.taskCreated
    var title: String = ""
    var subtitle: String? = nil
    var photoData: Data? = nil
    var timestamp: Date = Date()

    var member: HouseholdMember?
    var relatedAssetId: UUID? = nil
    var relatedTaskId: UUID? = nil

    // Denormalized fields for ambient surfaces / offline / dead relationships
    var assetName: String? = nil
    var assetTypeRaw: String? = nil

    init(
        type: HouseholdEventType = .taskCreated,
        title: String = "",
        subtitle: String? = nil,
        timestamp: Date = Date()
    ) {
        self.id = UUID()
        self.type = type
        self.title = title
        self.subtitle = subtitle
        self.timestamp = timestamp
    }

    var assetType: AssetType? {
        guard let assetTypeRaw else { return nil }
        return AssetType(rawValue: assetTypeRaw)
    }
}
