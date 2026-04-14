import Foundation
import SwiftData
import Observation
import WidgetKit

@Observable
@MainActor
final class TaskViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Create

    @discardableResult
    func createTask(
        on asset: Asset,
        title: String,
        description: String? = nil,
        eta: TaskETA = .none,
        assignee: HouseholdMember? = nil,
        requiresPhoto: Bool = false,
        createdBy: HouseholdMember? = nil
    ) -> ServiceTask {
        let task = ServiceTask(title: title, eta: eta, requiresPhoto: requiresPhoto)
        task.taskDescription = description
        task.asset = asset
        task.assignee = assignee
        task.createdBy = createdBy
        task.status = assignee == nil ? .open : .claimed

        // Auto-attach context from most recent completed similar task
        if let lastCompleted = asset.tasks
            .filter({ $0.title == title && $0.status == .completed })
            .sorted(by: { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) })
            .first
        {
            task.contextLastBrand = lastCompleted.contextLastBrand
            task.contextLastSize = lastCompleted.contextLastSize
            task.contextNotes = lastCompleted.completionNotes ?? lastCompleted.contextNotes
            task.contextPhotoData = lastCompleted.contextPhotoData
        }

        modelContext.insert(task)

        // Feed event
        let event = HouseholdEvent(
            type: assignee != nil ? .taskAssigned : .taskCreated,
            title: assignee != nil
                ? "\(createdBy?.name ?? "Someone") assigned \(title)"
                : "\(createdBy?.name ?? "Someone") added \(title)",
            subtitle: "\(asset.name)\(assignee != nil ? " — \(assignee!.name), \(eta.displayName)" : "")",
            timestamp: Date()
        )
        event.member = createdBy
        event.relatedAssetId = asset.id
        event.relatedTaskId = task.id
        event.assetName = asset.name
        event.assetTypeRaw = asset.type.rawValue
        modelContext.insert(event)

        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        return task
    }

    // MARK: - Lifecycle

    func claim(_ task: ServiceTask, by member: HouseholdMember) {
        task.assignee = member
        task.status = .claimed
        let event = HouseholdEvent(
            type: .taskClaimed,
            title: "\(member.name) claimed \(task.title)",
            subtitle: task.asset?.name,
            timestamp: Date()
        )
        event.member = member
        event.relatedAssetId = task.asset?.id
        event.relatedTaskId = task.id
        event.assetName = task.asset?.name
        event.assetTypeRaw = task.asset?.type.rawValue
        modelContext.insert(event)
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    func snooze(_ task: ServiceTask, days: Int = 1) {
        task.status = .snoozed
        task.snoozedUntil = Calendar.current.date(byAdding: .day, value: days, to: Date())
        let event = HouseholdEvent(
            type: .taskSnoozed,
            title: "\(task.title) snoozed",
            subtitle: task.asset?.name,
            timestamp: Date()
        )
        event.member = task.assignee
        event.relatedAssetId = task.asset?.id
        event.relatedTaskId = task.id
        event.assetName = task.asset?.name
        event.assetTypeRaw = task.asset?.type.rawValue
        modelContext.insert(event)
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    func reassign(_ task: ServiceTask, to member: HouseholdMember) {
        task.assignee = member
        task.status = .claimed
        let event = HouseholdEvent(
            type: .taskAssigned,
            title: "\(task.title) reassigned to \(member.name)",
            subtitle: task.asset?.name,
            timestamp: Date()
        )
        event.relatedAssetId = task.asset?.id
        event.relatedTaskId = task.id
        event.assetName = task.asset?.name
        event.assetTypeRaw = task.asset?.type.rawValue
        modelContext.insert(event)
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    @discardableResult
    func complete(
        _ task: ServiceTask,
        by member: HouseholdMember?,
        photoData: Data? = nil,
        notes: String? = nil,
        cost: Double? = nil
    ) -> HouseholdEvent {
        task.status = .completed
        task.completedAt = Date()
        task.completedBy = member
        task.completionPhotoData = photoData
        task.completionNotes = notes
        task.completionCost = cost

        let title: String
        if let member {
            title = "\(member.name) completed \(task.title)"
        } else {
            title = "\(task.title) completed"
        }

        var subtitleParts: [String] = []
        if let asset = task.asset { subtitleParts.append(asset.name) }
        if let cost { subtitleParts.append(String(format: "$%.2f", cost)) }

        let event = HouseholdEvent(
            type: .taskCompleted,
            title: title,
            subtitle: subtitleParts.joined(separator: " — "),
            timestamp: Date()
        )
        event.member = member
        event.photoData = photoData
        event.relatedAssetId = task.asset?.id
        event.relatedTaskId = task.id
        event.assetName = task.asset?.name
        event.assetTypeRaw = task.asset?.type.rawValue
        modelContext.insert(event)

        // Also create a ServiceRecord for the asset history
        if let asset = task.asset {
            let record = ServiceRecord(title: task.title, date: Date(), cost: cost)
            record.recordDescription = notes
            record.photoData = photoData
            record.asset = asset
            record.performedBy = member
            modelContext.insert(record)
        }

        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        return event
    }

    // MARK: - Delete

    func delete(_ task: ServiceTask) {
        modelContext.delete(task)
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
