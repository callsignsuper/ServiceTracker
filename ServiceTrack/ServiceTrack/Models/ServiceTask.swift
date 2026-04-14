import Foundation
import SwiftData

enum TaskETA: String, Codable, CaseIterable, Identifiable {
    case today
    case thisWeek
    case thisMonth
    case none

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .today: return "Today"
        case .thisWeek: return "This Week"
        case .thisMonth: return "This Month"
        case .none: return "No Deadline"
        }
    }

    /// Number of days from creation after which this task becomes overdue.
    var overdueAfterDays: Int? {
        switch self {
        case .today: return 1
        case .thisWeek: return 7
        case .thisMonth: return 31
        case .none: return nil
        }
    }
}

enum TaskStatus: String, Codable, CaseIterable {
    case open
    case claimed
    case completed
    case snoozed
}

@Model
final class ServiceTask {
    var id: UUID = UUID()
    var title: String = ""
    var taskDescription: String? = nil
    var eta: TaskETA = TaskETA.none
    var status: TaskStatus = TaskStatus.open
    var requiresPhoto: Bool = false
    var createdAt: Date = Date()
    var completedAt: Date? = nil
    var snoozedUntil: Date? = nil
    var completionPhotoData: Data? = nil
    var completionNotes: String? = nil
    var completionCost: Double? = nil

    // Auto-attached context (the "briefing" from SCAMPER #2)
    var contextLastBrand: String? = nil
    var contextLastSize: String? = nil
    var contextNotes: String? = nil
    var contextPhotoData: Data? = nil

    var asset: Asset?
    var assignee: HouseholdMember?
    var completedBy: HouseholdMember?
    var createdBy: HouseholdMember?

    // Calendar
    var calendarEventIdentifier: String? = nil

    // Recurring
    var isRecurring: Bool = false
    var recurringIntervalDays: Int? = nil
    var recurringIntervalMiles: Double? = nil
    var recurringIntervalHours: Double? = nil

    init(
        title: String = "",
        eta: TaskETA = .none,
        status: TaskStatus = .open,
        requiresPhoto: Bool = false
    ) {
        self.id = UUID()
        self.title = title
        self.eta = eta
        self.status = status
        self.requiresPhoto = requiresPhoto
        self.createdAt = Date()
    }

    // MARK: - Derived

    var isOverdue: Bool {
        guard status != .completed else { return false }
        if status == .snoozed, let snoozedUntil, snoozedUntil > Date() {
            return false
        }
        guard let overdueAfterDays = eta.overdueAfterDays else { return false }
        let cutoff = Calendar.current.date(byAdding: .day, value: overdueAfterDays, to: createdAt) ?? createdAt
        return Date() > cutoff
    }

    var isDueToday: Bool {
        eta == .today && status != .completed
    }
}
