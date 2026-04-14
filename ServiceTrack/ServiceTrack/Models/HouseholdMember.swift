import Foundation
import SwiftData

@Model
final class HouseholdMember {
    var id: UUID = UUID()
    var name: String = ""
    var avatarSystemName: String = "person.circle.fill"
    var avatarColor: String = "blue"
    var isCurrentUser: Bool = false
    var createdAt: Date = Date()

    var household: Household?

    @Relationship(inverse: \ServiceTask.assignee)
    var assignedTasks: [ServiceTask] = []

    @Relationship(inverse: \ServiceTask.completedBy)
    var completedTasks: [ServiceTask] = []

    @Relationship(inverse: \HouseholdEvent.member)
    var events: [HouseholdEvent] = []

    init(
        name: String = "",
        avatarSystemName: String = "person.circle.fill",
        avatarColor: String = "blue",
        isCurrentUser: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.avatarSystemName = avatarSystemName
        self.avatarColor = avatarColor
        self.isCurrentUser = isCurrentUser
        self.createdAt = Date()
    }
}
