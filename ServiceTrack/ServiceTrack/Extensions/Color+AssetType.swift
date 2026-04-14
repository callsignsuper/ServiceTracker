import SwiftUI

extension Color {
    // Health status (exact brand values)
    static let healthGreen = Color(red: 52.0 / 255.0, green: 199.0 / 255.0, blue: 89.0 / 255.0)
    static let healthYellow = Color(red: 255.0 / 255.0, green: 149.0 / 255.0, blue: 0.0 / 255.0)
    static let healthRed = Color(red: 255.0 / 255.0, green: 59.0 / 255.0, blue: 48.0 / 255.0)

    /// Map a string color name (as stored on models) to a SwiftUI Color.
    static func named(_ name: String) -> Color {
        switch name.lowercased() {
        case "blue": return .blue
        case "orange": return .orange
        case "teal": return .teal
        case "green": return .green
        case "red": return .red
        case "yellow": return .yellow
        case "purple": return .purple
        case "pink": return .pink
        case "mint": return .mint
        case "indigo": return .indigo
        case "cyan": return .cyan
        case "brown": return .brown
        case "gray", "grey": return .gray
        default: return .accentColor
        }
    }

    static func forAssetType(_ type: AssetType) -> Color {
        Color.named(type.colorName)
    }

    static func forHealth(_ status: HealthStatus) -> Color {
        switch status {
        case .green: return .healthGreen
        case .yellow: return .healthYellow
        case .red: return .healthRed
        }
    }
}
