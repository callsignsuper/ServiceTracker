import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class RunwayViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Deferred Maintenance

    struct DeferredItem: Identifiable {
        let id: UUID
        let taskTitle: String
        let assetName: String
        let assetType: AssetType
        let daysOverdue: Int
        let estimatedCost: Double?
    }

    func computeDeferredMaintenance() -> [DeferredItem] {
        let descriptor = FetchDescriptor<ServiceTask>()
        guard let allTasks = try? modelContext.fetch(descriptor) else { return [] }

        return allTasks
            .filter { $0.isOverdue }
            .compactMap { task -> DeferredItem? in
                guard let asset = task.asset else { return nil }
                let days = Calendar.current.dateComponents([.day], from: task.createdAt, to: Date()).day ?? 0

                // Estimate cost from historical records with same title on same asset
                let historicalCosts = asset.serviceRecords
                    .filter { $0.title == task.title }
                    .compactMap(\.cost)
                let avgCost: Double? = historicalCosts.isEmpty ? nil : historicalCosts.reduce(0, +) / Double(historicalCosts.count)

                return DeferredItem(
                    id: task.id,
                    taskTitle: task.title,
                    assetName: asset.name,
                    assetType: asset.type,
                    daysOverdue: days,
                    estimatedCost: avgCost
                )
            }
            .sorted { $0.daysOverdue > $1.daysOverdue }
    }

    func totalDeferredCost() -> Double {
        computeDeferredMaintenance()
            .compactMap(\.estimatedCost)
            .reduce(0, +)
    }

    // MARK: - Total Cost of Ownership

    struct TCOBreakdown: Identifiable {
        let id: UUID
        let assetName: String
        let assetType: AssetType
        let totalCost: Double
        let recordCount: Int
        let avgCostPerService: Double
    }

    func computeTCO() -> [TCOBreakdown] {
        let descriptor = FetchDescriptor<Asset>()
        guard let assets = try? modelContext.fetch(descriptor) else { return [] }

        return assets
            .filter { $0.parent == nil }
            .map { asset in
                let costs = asset.serviceRecords.compactMap(\.cost)
                let total = costs.reduce(0, +)
                return TCOBreakdown(
                    id: asset.id,
                    assetName: asset.name,
                    assetType: asset.type,
                    totalCost: total,
                    recordCount: asset.serviceRecords.count,
                    avgCostPerService: costs.isEmpty ? 0 : total / Double(costs.count)
                )
            }
            .sorted { $0.totalCost > $1.totalCost }
    }

    func totalCostAllAssets() -> Double {
        computeTCO().map(\.totalCost).reduce(0, +)
    }
}
