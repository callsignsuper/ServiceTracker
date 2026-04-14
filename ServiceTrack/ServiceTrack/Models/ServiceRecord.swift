import Foundation
import SwiftData

@Model
final class ServiceRecord {
    var id: UUID = UUID()
    var title: String = ""
    var recordDescription: String? = nil
    var date: Date = Date()
    var cost: Double? = nil
    var provider: String? = nil
    var mileageAtService: Double? = nil
    var hoursAtService: Double? = nil
    var photoData: Data? = nil
    var notes: String? = nil
    var createdAt: Date = Date()

    var asset: Asset?
    var performedBy: HouseholdMember?

    init(
        title: String = "",
        date: Date = Date(),
        cost: Double? = nil,
        provider: String? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.date = date
        self.cost = cost
        self.provider = provider
        self.createdAt = Date()
    }
}
