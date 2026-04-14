import Foundation
import SwiftData

/// Queries SwiftData for widget timeline data.
/// Used by both the main app (for WidgetCenter reload) and the widget extension.
enum WidgetDataService {

    struct NextTaskData {
        let title: String
        let subtitle: String
        let assetSymbol: String
        let assetColorName: String
        let overdue: Bool
    }

    struct RingsData {
        let safe: Double
        let fresh: Double
        let shared: Double
        let overdueCount: Int
    }

    static func nextTask(context: ModelContext) -> NextTaskData? {
        let descriptor = FetchDescriptor<ServiceTask>()
        guard let allTasks = try? context.fetch(descriptor) else { return nil }

        let open = allTasks
            .filter { $0.status != .completed && $0.status != .snoozed }
            .sorted { t1, t2 in
                if t1.isOverdue != t2.isOverdue { return t1.isOverdue }
                return t1.createdAt < t2.createdAt
            }

        guard let top = open.first else { return nil }

        return NextTaskData(
            title: top.title,
            subtitle: "\(top.assignee?.name ?? "Unassigned"), \(top.eta.displayName)",
            assetSymbol: top.asset?.type.systemImage ?? "questionmark",
            assetColorName: top.asset?.type.colorName ?? "blue",
            overdue: top.isOverdue
        )
    }

    static func ringState(context: ModelContext) -> RingsData {
        guard
            let household = try? context.fetch(FetchDescriptor<Household>()).first
        else {
            return RingsData(safe: 1, fresh: 1, shared: 0, overdueCount: 0)
        }

        let allTasks: [ServiceTask] = household.assets.flatMap { $0.tasks }
        let openTasks = allTasks.filter { $0.status != .completed }
        let overdue = openTasks.filter { $0.isOverdue }

        let safe: Double = openTasks.isEmpty ? 1.0 : 1.0 - (Double(overdue.count) / Double(openTasks.count))

        let calendar = Calendar.current
        let monthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        let recurringCompletedThisMonth = allTasks.filter {
            $0.isRecurring && $0.status == .completed && ($0.completedAt ?? .distantPast) >= monthStart
        }
        let recurringTotal = allTasks.filter { $0.isRecurring }
        let fresh: Double = recurringTotal.isEmpty ? 1.0 : Double(recurringCompletedThisMonth.count) / Double(recurringTotal.count)

        let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let members = household.members
        let contributors = members.filter { member in
            allTasks.contains { t in
                t.completedBy?.id == member.id && (t.completedAt ?? .distantPast) >= weekStart
            }
        }
        let shared: Double = members.isEmpty ? 0.0 : Double(contributors.count) / Double(members.count)

        return RingsData(safe: safe, fresh: fresh, shared: shared, overdueCount: overdue.count)
    }
}
