import Foundation
import SwiftData

enum AssetType: String, Codable, CaseIterable, Identifiable {
    case car
    case motorcycle
    case boat
    case home

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .car: return "Car"
        case .motorcycle: return "Motorcycle"
        case .boat: return "Boat"
        case .home: return "Home"
        }
    }

    var systemImage: String {
        switch self {
        case .car: return "car.fill"
        case .motorcycle: return "bicycle"
        case .boat: return "sailboat.fill"
        case .home: return "house.fill"
        }
    }

    var colorName: String {
        switch self {
        case .car: return "blue"
        case .motorcycle: return "orange"
        case .boat: return "teal"
        case .home: return "green"
        }
    }

    var trackingUnit: String {
        switch self {
        case .car, .motorcycle: return "miles"
        case .boat: return "hours"
        case .home: return ""
        }
    }

    /// Pre-built task title suggestions for this asset type.
    var suggestedTaskTitles: [String] {
        switch self {
        case .car:
            return ["Oil Change", "Tire Rotation", "Brake Inspection", "Air Filter", "Wiper Blades", "Registration Renewal", "Inspection"]
        case .motorcycle:
            return ["Oil Change", "Chain Lube", "Tire Check", "Brake Pads", "Coolant"]
        case .boat:
            return ["Oil Change", "Hull Cleaning", "Winterization", "Battery Check", "Safety Equipment Check"]
        case .home:
            return ["HVAC Filter", "Gutter Cleaning", "Smoke Detector Battery", "Water Heater Flush", "Roof Inspection", "Pest Treatment", "Furnace Service"]
        }
    }
}

@Model
final class Asset {
    var id: UUID = UUID()
    var name: String = ""
    var type: AssetType = AssetType.car
    var heroPhotoData: Data? = nil
    var year: Int? = nil
    var make: String? = nil
    var model: String? = nil
    var installDate: Date? = nil
    var brand: String? = nil
    var modelNumber: String? = nil
    var serialNumber: String? = nil
    var warrantyEndDate: Date? = nil
    var currentMileage: Double? = nil
    var address: String? = nil
    var notes: String? = nil
    var createdAt: Date = Date()

    var household: Household?

    // Recursive: parent/children
    var parent: Asset?

    @Relationship(deleteRule: .cascade, inverse: \Asset.parent)
    var children: [Asset] = []

    @Relationship(deleteRule: .cascade, inverse: \ServiceTask.asset)
    var tasks: [ServiceTask] = []

    @Relationship(deleteRule: .cascade, inverse: \ServiceRecord.asset)
    var serviceRecords: [ServiceRecord] = []

    @Relationship(deleteRule: .cascade, inverse: \Document.asset)
    var documents: [Document] = []

    init(
        name: String = "",
        type: AssetType = .car,
        year: Int? = nil,
        make: String? = nil,
        model: String? = nil,
        address: String? = nil,
        currentMileage: Double? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.type = type
        self.year = year
        self.make = make
        self.model = model
        self.address = address
        self.currentMileage = currentMileage
        self.createdAt = Date()
    }

    // MARK: - Derived

    /// All open tasks (not completed).
    var openTasks: [ServiceTask] {
        tasks.filter { $0.status != .completed }
    }

    /// Overdue tasks: ETA == today and createdAt is past today, or ETA == thisWeek with age > 7d, etc.
    var overdueTasks: [ServiceTask] {
        openTasks.filter { $0.isOverdue }
    }

    /// Simple health: red if any overdue, yellow if due-soon, else green.
    var healthStatus: HealthStatus {
        if !overdueTasks.isEmpty { return .red }
        if openTasks.contains(where: { $0.eta == .today || $0.eta == .thisWeek }) { return .yellow }
        return .green
    }
}

enum HealthStatus {
    case green
    case yellow
    case red
}
