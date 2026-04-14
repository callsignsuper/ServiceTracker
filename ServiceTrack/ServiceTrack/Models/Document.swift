import Foundation
import SwiftData

enum DocumentType: String, Codable, CaseIterable, Identifiable {
    case receipt
    case warranty
    case manual
    case insurance
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .receipt: return "Receipt"
        case .warranty: return "Warranty"
        case .manual: return "Manual"
        case .insurance: return "Insurance"
        case .other: return "Other"
        }
    }

    var systemImage: String {
        switch self {
        case .receipt: return "receipt"
        case .warranty: return "shield.checkerboard"
        case .manual: return "book.fill"
        case .insurance: return "building.columns.fill"
        case .other: return "doc.fill"
        }
    }
}

@Model
final class Document {
    var id: UUID = UUID()
    var title: String = ""
    var type: DocumentType = DocumentType.other
    var imageData: Data? = nil
    var extractedText: String? = nil
    var extractedCost: Double? = nil
    var extractedDate: Date? = nil
    var extractedVendor: String? = nil
    var createdAt: Date = Date()

    var asset: Asset?

    init(
        title: String,
        type: DocumentType = .other,
        imageData: Data? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.type = type
        self.imageData = imageData
        self.createdAt = Date()
    }
}
