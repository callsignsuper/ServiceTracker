import SwiftUI

/// The three-ring Household Health indicator — the visual spine of ServiceTrack.
/// Used in: Feed (large), Widget (medium), Watch complication (compact).
struct ThreeRingsView: View {
    let safe: Double     // 0...1 (green)
    let fresh: Double    // 0...1 (blue)
    let shared: Double   // 0...1 (orange)
    var size: Size = .large
    var centerContent: Bool = true
    var overdueCount: Int = 0

    enum Size {
        case large
        case medium
        case compact

        var outerDiameter: CGFloat {
            switch self {
            case .large: return 160
            case .medium: return 84
            case .compact: return 48
            }
        }

        var lineWidth: CGFloat {
            switch self {
            case .large: return 12
            case .medium: return 6
            case .compact: return 4
            }
        }

        var spacing: CGFloat {
            switch self {
            case .large: return 16
            case .medium: return 10
            case .compact: return 6
            }
        }

        var centerFontSize: CGFloat {
            switch self {
            case .large: return 32
            case .medium: return 16
            case .compact: return 10
            }
        }
    }

    var allClosed: Bool {
        safe >= 0.999 && fresh >= 0.999 && shared >= 0.999
    }

    var body: some View {
        let outer = size.outerDiameter
        let line = size.lineWidth
        let spacing = size.spacing

        ZStack {
            RingView(progress: safe, color: .healthGreen, lineWidth: line)
                .frame(width: outer, height: outer)

            RingView(progress: fresh, color: .blue, lineWidth: line)
                .frame(width: outer - (line * 2 + spacing), height: outer - (line * 2 + spacing))

            RingView(progress: shared, color: .orange, lineWidth: line)
                .frame(width: outer - (line * 4 + spacing * 2), height: outer - (line * 4 + spacing * 2))

            if centerContent {
                centerLabel
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(a11yLabel)
    }

    @ViewBuilder
    private var centerLabel: some View {
        if allClosed {
            Image(systemName: "checkmark")
                .font(.system(size: size.centerFontSize, weight: .bold))
                .foregroundStyle(Color.healthGreen)
                .transition(.scale.combined(with: .opacity))
        } else if overdueCount > 0 {
            VStack(spacing: 0) {
                Text("\(overdueCount)")
                    .font(.system(size: size.centerFontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.healthRed)
                if size == .large {
                    Text("overdue")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        } else {
            Image(systemName: "leaf.fill")
                .font(.system(size: size.centerFontSize * 0.7))
                .foregroundStyle(.secondary.opacity(0.5))
        }
    }

    private var a11yLabel: String {
        let s = Int((safe * 100).rounded())
        let f = Int((fresh * 100).rounded())
        let sh = Int((shared * 100).rounded())
        return "Household health: \(s) percent safe, \(f) percent fresh, \(sh) percent shared. \(overdueCount) overdue."
    }
}

#Preview("Large") {
    ThreeRingsView(safe: 0.85, fresh: 0.6, shared: 0.5, size: .large, overdueCount: 2)
        .padding()
}

#Preview("All closed") {
    ThreeRingsView(safe: 1.0, fresh: 1.0, shared: 1.0, size: .large)
        .padding()
}

#Preview("Medium") {
    ThreeRingsView(safe: 0.7, fresh: 0.5, shared: 0.3, size: .medium, overdueCount: 1)
        .padding()
}
