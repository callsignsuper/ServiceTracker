import Foundation
import SwiftData

/// Seed data for SwiftUI previews.
enum PreviewData {
    @MainActor
    static let container: ModelContainer = {
        let schema = Schema([
            Household.self,
            HouseholdMember.self,
            Asset.self,
            ServiceTask.self,
            ServiceRecord.self,
            HouseholdEvent.self,
            Document.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext

        let household = Household(name: "The Johnsons")
        context.insert(household)

        let maria = HouseholdMember(name: "Maria", avatarColor: "purple", isCurrentUser: true)
        maria.household = household
        let alex = HouseholdMember(name: "Alex", avatarColor: "blue")
        alex.household = household
        context.insert(maria)
        context.insert(alex)

        let honda = Asset(
            name: "Honda CR-V",
            type: .car,
            year: 2021,
            make: "Honda",
            model: "CR-V",
            currentMileage: 47250
        )
        honda.household = household
        context.insert(honda)

        let home = Asset(name: "123 Oak Street", type: .home, address: "123 Oak Street, Springfield")
        home.household = household
        context.insert(home)

        let hvac = Asset(name: "HVAC", type: .home)
        hvac.parent = home
        hvac.household = household
        context.insert(hvac)

        let boat = Asset(name: "Sea Ray 190", type: .boat, year: 2019, make: "Sea Ray", model: "190 SPX")
        boat.household = household
        context.insert(boat)

        // Open tasks
        let hvacTask = ServiceTask(title: "Change HVAC filter", eta: .today, requiresPhoto: false)
        hvacTask.asset = home
        hvacTask.assignee = alex
        hvacTask.createdBy = maria
        hvacTask.contextLastBrand = "Filtrete"
        hvacTask.contextLastSize = "16x25x1"
        hvacTask.status = .claimed
        context.insert(hvacTask)

        let oilTask = ServiceTask(title: "Oil change", eta: .thisWeek)
        oilTask.asset = honda
        oilTask.assignee = maria
        oilTask.createdBy = maria
        oilTask.status = .claimed
        context.insert(oilTask)

        // Events (feed seeding)
        let e1 = HouseholdEvent(
            type: .taskCompleted,
            title: "Alex changed the oil",
            subtitle: "Honda CR-V — $68 at Jiffy Lube",
            timestamp: Date().addingTimeInterval(-3600)
        )
        e1.member = alex
        e1.assetName = "Honda CR-V"
        e1.assetTypeRaw = AssetType.car.rawValue
        context.insert(e1)

        let e2 = HouseholdEvent(
            type: .taskAssigned,
            title: "Maria assigned HVAC filter",
            subtitle: "123 Oak Street — Alex, this week",
            timestamp: Date().addingTimeInterval(-7200)
        )
        e2.member = maria
        e2.assetName = "123 Oak Street"
        e2.assetTypeRaw = AssetType.home.rawValue
        context.insert(e2)

        let e3 = HouseholdEvent(
            type: .assetAdded,
            title: "Boat added to household",
            subtitle: "Sea Ray 190 SPX",
            timestamp: Date().addingTimeInterval(-86400)
        )
        e3.member = alex
        e3.assetName = "Sea Ray 190"
        e3.assetTypeRaw = AssetType.boat.rawValue
        context.insert(e3)

        try? context.save()
        return container
    }()
}
