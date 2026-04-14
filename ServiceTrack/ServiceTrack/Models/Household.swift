import Foundation
import SwiftData

@Model
final class Household {
    var id: UUID = UUID()
    var name: String = "My Household"
    var createdAt: Date = Date()

    @Relationship(deleteRule: .cascade, inverse: \Asset.household)
    var assets: [Asset] = []

    @Relationship(deleteRule: .cascade, inverse: \HouseholdMember.household)
    var members: [HouseholdMember] = []

    init(name: String = "My Household") {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
    }
}
