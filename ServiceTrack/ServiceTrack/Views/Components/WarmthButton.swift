import SwiftUI

/// A primary action button with built-in haptic feedback and warm styling.
struct WarmthButton: View {
    let title: String
    var systemImage: String? = nil
    var style: Style = .prominent
    let action: () -> Void

    enum Style {
        case prominent
        case bordered
        case plain
    }

    var body: some View {
        Button {
            HapticService.selection()
            action()
        } label: {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
        }
        .buttonStyle(.plain)
        .foregroundStyle(style == .prominent ? .white : Color.accentColor)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(style == .prominent ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.thinMaterial))
        }
        .overlay {
            if style == .bordered {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.accentColor.opacity(0.35), lineWidth: 1)
            }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        WarmthButton(title: "Get Started", systemImage: "arrow.right", action: {})
        WarmthButton(title: "Skip", style: .bordered, action: {})
    }
    .padding()
}
