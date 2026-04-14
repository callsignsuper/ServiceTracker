import Foundation
import SwiftData
@testable import ServiceTrack

enum TestHelpers {

    @MainActor
    static func makeContainer() -> ModelContainer {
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
        return try! ModelContainer(for: schema, configurations: [config])
    }

    @MainActor
    static func seedHousehold(in context: ModelContext) -> Household {
        let household = Household(name: "Test Home")
        context.insert(household)

        let alice = HouseholdMember(name: "Alice", avatarColor: "blue")
        alice.isCurrentUser = true
        alice.household = household

        let bob = HouseholdMember(name: "Bob", avatarColor: "orange")
        bob.household = household

        context.insert(alice)
        context.insert(bob)

        let car = Asset(name: "Honda Civic", type: .car, year: 2022, make: "Honda", model: "Civic")
        car.household = household
        context.insert(car)

        let home = Asset(name: "Main House", type: .home, address: "123 Elm St")
        home.household = household
        context.insert(home)

        try? context.save()
        return household
    }

    @MainActor
    static func firstAsset(in context: ModelContext) -> Asset? {
        let descriptor = FetchDescriptor<Asset>()
        return (try? context.fetch(descriptor))?.first
    }

    @MainActor
    static func firstMember(in context: ModelContext) -> HouseholdMember? {
        let descriptor = FetchDescriptor<HouseholdMember>()
        return (try? context.fetch(descriptor))?.first
    }

    @MainActor
    static func allTasks(in context: ModelContext) -> [ServiceTask] {
        (try? context.fetch(FetchDescriptor<ServiceTask>())) ?? []
    }

    @MainActor
    static func allEvents(in context: ModelContext) -> [HouseholdEvent] {
        (try? context.fetch(FetchDescriptor<HouseholdEvent>())) ?? []
    }
}
