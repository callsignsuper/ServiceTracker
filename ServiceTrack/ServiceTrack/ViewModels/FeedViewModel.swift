import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class FeedViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Rings calculation

    struct RingState: Equatable {
        var safe: Double   // 0..1, % of open tasks not overdue
        var fresh: Double  // 0..1, % of recurring tasks completed on time this month
        var shared: Double // 0..1, % of members who completed something this week

        var allClosed: Bool {
            safe >= 0.999 && fresh >= 0.999 && shared >= 0.999
        }
    }

    func computeRingState() -> RingState {
        guard
            let household = try? modelContext.fetch(FetchDescriptor<Household>()).first
        else {
            return RingState(safe: 0, fresh: 0, shared: 0)
        }

        let allTasks: [ServiceTask] = household.assets.flatMap { $0.tasks }
        let openTasks = allTasks.filter { $0.status != .completed }
        let overdue = openTasks.filter { $0.isOverdue }

        let safe: Double = {
            if openTasks.isEmpty { return 1.0 }
            return 1.0 - (Double(overdue.count) / Double(openTasks.count))
        }()

        // Fresh: recurring tasks completed on time this month vs total expected
        let calendar = Calendar.current
        let monthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        let recurringCompletedThisMonth = allTasks.filter {
            $0.isRecurring && $0.status == .completed && ($0.completedAt ?? .distantPast) >= monthStart
        }
        let recurringTotal = allTasks.filter { $0.isRecurring }
        let fresh: Double = {
            if recurringTotal.isEmpty { return 1.0 }
            return Double(recurringCompletedThisMonth.count) / Double(recurringTotal.count)
        }()

        // Shared: % of members who completed at least one task this week
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let members = household.members
        let contributors = members.filter { member in
            allTasks.contains { t in
                t.completedBy?.id == member.id && (t.completedAt ?? .distantPast) >= weekStart
            }
        }
        let shared: Double = {
            if members.isEmpty { return 0.0 }
            return Double(contributors.count) / Double(members.count)
        }()

        return RingState(safe: safe, fresh: fresh, shared: shared)
    }

    // MARK: - Feed data

    func fetchEvents(limit: Int = 100) -> [HouseholdEvent] {
        var descriptor = FetchDescriptor<HouseholdEvent>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func fetchOverdueTasks() -> [ServiceTask] {
        let descriptor = FetchDescriptor<ServiceTask>()
        let all = (try? modelContext.fetch(descriptor)) ?? []
        return all.filter { $0.isOverdue }
    }

    func overdueCount() -> Int {
        fetchOverdueTasks().count
    }
}
