import AppIntents
import SwiftData

struct AssetEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Asset")
    static let defaultQuery = AssetEntityQuery()

    var id: UUID
    var name: String
    var typeName: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(typeName)")
    }
}

struct AssetEntityQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [AssetEntity] {
        let container = SharedModelContainer.create(cloudKit: false)
        let context = ModelContext(container)
        let descriptor = FetchDescriptor<Asset>()
        let assets = (try? context.fetch(descriptor)) ?? []
        return assets
            .filter { identifiers.contains($0.id) }
            .map { AssetEntity(id: $0.id, name: $0.name, typeName: $0.type.displayName) }
    }

    func suggestedEntities() async throws -> [AssetEntity] {
        let container = SharedModelContainer.create(cloudKit: false)
        let context = ModelContext(container)
        let descriptor = FetchDescriptor<Asset>()
        let assets = (try? context.fetch(descriptor)) ?? []
        return assets
            .filter { $0.parent == nil }
            .map { AssetEntity(id: $0.id, name: $0.name, typeName: $0.type.displayName) }
    }
}
