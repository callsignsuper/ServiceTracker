import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class HouseholdViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Current household

    func currentHousehold() -> Household? {
        let descriptor = FetchDescriptor<Household>()
        return (try? modelContext.fetch(descriptor))?.first
    }

    func ensureHousehold(name: String = "My Household") -> Household {
        if let h = currentHousehold() { return h }
        let h = Household(name: name)
        modelContext.insert(h)
        try? modelContext.save()
        return h
    }

    func currentMember() -> HouseholdMember? {
        guard let h = currentHousehold() else { return nil }
        return h.members.first(where: { $0.isCurrentUser }) ?? h.members.first
    }

    // MARK: - Members

    func addMember(name: String, avatarColor: String = "blue", isCurrentUser: Bool = false) {
        guard let h = currentHousehold() else { return }
        let m = HouseholdMember(
            name: name,
            avatarSystemName: "person.circle.fill",
            avatarColor: avatarColor,
            isCurrentUser: isCurrentUser
        )
        m.household = h
        modelContext.insert(m)
        try? modelContext.save()
    }

    func removeMember(_ member: HouseholdMember) {
        modelContext.delete(member)
        try? modelContext.save()
    }

    func updateMember(_ member: HouseholdMember, name: String, avatarColor: String) {
        member.name = name
        member.avatarColor = avatarColor
        try? modelContext.save()
    }

    // MARK: - Household name

    func updateHouseholdName(_ name: String) {
        guard let h = currentHousehold() else { return }
        h.name = name
        try? modelContext.save()
    }
}
