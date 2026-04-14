import SwiftUI

/// A rounded, colored icon for an asset type. Reused everywhere an asset
/// is displayed — asset list, feed cards, task detail, widgets.
struct AssetIconView: View {
    let type: AssetType
    var size: CGFloat = 44
    var showBackground: Bool = true

    var body: some View {
        ZStack {
            if showBackground {
                RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.forAssetType(type).opacity(0.9),
                                Color.forAssetType(type).opacity(0.65)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)
            }
            Image(systemName: type.systemImage)
                .font(.system(size: size * 0.5, weight: .semibold))
                .foregroundStyle(.white)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(type.displayName)
    }
}

#Preview {
    HStack(spacing: 16) {
        AssetIconView(type: .car)
        AssetIconView(type: .motorcycle)
        AssetIconView(type: .boat)
        AssetIconView(type: .home)
    }
    .padding()
}
