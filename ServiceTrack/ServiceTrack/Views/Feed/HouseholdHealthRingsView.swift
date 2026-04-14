import SwiftUI

/// The three-ring Household Health panel at the top of the feed.
/// Expanded variant shows labels via matchedGeometryEffect when tapped.
struct HouseholdHealthRingsView: View {
    let state: FeedViewModel.RingState
    let overdueCount: Int
    @State private var expanded = false
    @Namespace private var ringNamespace

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 16) {
            if expanded {
                expandedView
            } else {
                collapsedView
            }
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.thinMaterial)
        }
        .onTapGesture {
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.5, dampingFraction: 0.8)) {
                expanded.toggle()
            }
            HapticService.selection()
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Tap to see detailed household health")
    }

    @ViewBuilder
    private var collapsedView: some View {
        HStack(spacing: 20) {
            ThreeRingsView(
                safe: state.safe,
                fresh: state.fresh,
                shared: state.shared,
                size: .large,
                overdueCount: overdueCount
            )
            .matchedGeometryEffect(id: "rings", in: ringNamespace)

            VStack(alignment: .leading, spacing: 4) {
                Text("Household Health")
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(subtitleText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var expandedView: some View {
        VStack(spacing: 20) {
            ThreeRingsView(
                safe: state.safe,
                fresh: state.fresh,
                shared: state.shared,
                size: .large,
                overdueCount: overdueCount
            )
            .matchedGeometryEffect(id: "rings", in: ringNamespace)
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 12) {
                RingLegendRow(color: .healthGreen, label: "Safe", value: state.safe)
                RingLegendRow(color: .blue, label: "Fresh", value: state.fresh)
                RingLegendRow(color: .orange, label: "Shared", value: state.shared)
            }
        }
    }

    private var subtitleText: String {
        if state.allClosed {
            return "All three rings closed 🌿"
        } else if overdueCount > 0 {
            return "\(overdueCount) \(overdueCount == 1 ? "task" : "tasks") overdue"
        } else {
            return "On track"
        }
    }
}

private struct RingLegendRow: View {
    let color: Color
    let label: String
    let value: Double

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            Text(label)
                .font(.subheadline)
                .fontWeight(.medium)
            Spacer()
            Text("\(Int((value * 100).rounded()))%")
                .font(.subheadline)
                .fontWeight(.semibold)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label) \(Int((value * 100).rounded())) percent")
    }
}

#Preview("Mid state") {
    HouseholdHealthRingsView(
        state: FeedViewModel.RingState(safe: 0.75, fresh: 0.5, shared: 0.33),
        overdueCount: 2
    )
    .padding()
}

#Preview("All closed") {
    HouseholdHealthRingsView(
        state: FeedViewModel.RingState(safe: 1.0, fresh: 1.0, shared: 1.0),
        overdueCount: 0
    )
    .padding()
}
