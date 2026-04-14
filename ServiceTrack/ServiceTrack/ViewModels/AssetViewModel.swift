import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class AssetViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    @discardableResult
    func createAsset(
        in household: Household,
        name: String,
        type: AssetType,
        year: Int? = nil,
        make: String? = nil,
        model: String? = nil,
        address: String? = nil,
        currentMileage: Double? = nil,
        heroPhotoData: Data? = nil,
        createdBy: HouseholdMember? = nil
    ) -> Asset {
        let asset = Asset(
            name: name,
            type: type,
            year: year,
            make: make,
            model: model,
            address: address,
            currentMileage: currentMileage
        )
        asset.heroPhotoData = heroPhotoData
        asset.household = household
        modelContext.insert(asset)

        // Feed event
        let event = HouseholdEvent(
            type: .assetAdded,
            title: "\(name) added to household",
            subtitle: type.displayName,
            timestamp: Date()
        )
        event.member = createdBy
        event.relatedAssetId = asset.id
        event.assetName = name
        event.assetTypeRaw = type.rawValue
        modelContext.insert(event)

        try? modelContext.save()
        return asset
    }

    func addSubAsset(to parent: Asset, name: String, type: AssetType = .home) -> Asset {
        let sub = Asset(name: name, type: type)
        sub.parent = parent
        sub.household = parent.household
        modelContext.insert(sub)
        try? modelContext.save()
        return sub
    }

    func updateAsset(
        _ asset: Asset,
        name: String? = nil,
        currentMileage: Double? = nil,
        notes: String? = nil,
        heroPhotoData: Data? = nil
    ) {
        if let name { asset.name = name }
        if let currentMileage { asset.currentMileage = currentMileage }
        if let notes { asset.notes = notes }
        if let heroPhotoData { asset.heroPhotoData = heroPhotoData }
        try? modelContext.save()
    }

    func deleteAsset(_ asset: Asset) {
        modelContext.delete(asset)
        try? modelContext.save()
    }
}
