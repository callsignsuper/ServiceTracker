import AppIntents
import SwiftData
import WidgetKit

struct LogServiceIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Service"
    static let description = IntentDescription("Log a service on one of your assets.")
    static let openAppWhenRun = false

    @Parameter(title: "Service")
    var serviceName: String

    @Parameter(title: "Asset")
    var asset: AssetEntity

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = SharedModelContainer.create(cloudKit: false)
        let context = ModelContext(container)

        let descriptor = FetchDescriptor<Asset>()
        let assets = (try? context.fetch(descriptor)) ?? []

        guard let target = assets.first(where: { $0.id == asset.id }) else {
            return .result(dialog: "Couldn't find that asset.")
        }

        let record = ServiceRecord(title: serviceName, date: Date())
        record.asset = target
        context.insert(record)

        let event = HouseholdEvent(
            type: .serviceLogged,
            title: "\(serviceName) logged",
            subtitle: target.name
        )
        event.relatedAssetId = target.id
        event.assetName = target.name
        event.assetTypeRaw = target.type.rawValue
        context.insert(event)

        try? context.save()
        WidgetCenter.shared.reloadAllTimelines()

        return .result(dialog: "Logged \(serviceName) on \(target.name).")
    }
}
