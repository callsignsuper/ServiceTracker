import SwiftUI
import SwiftData

struct RunwayView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var deferredItems: [RunwayViewModel.DeferredItem] = []
    @State private var tcoItems: [RunwayViewModel.TCOBreakdown] = []
    @State private var totalDeferred: Double = 0
    @State private var totalCost: Double = 0

    var body: some View {
        NavigationStack {
            mainContent
                .navigationTitle("Runway")
                .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                deferredSection
                tcoSection
                Color.clear.frame(height: 60)
            }
            .padding(16)
        }
        .refreshable { recompute() }
        .onAppear { recompute() }
    }

    @ViewBuilder
    private var deferredSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Deferred Maintenance")
                .font(.headline)
                .padding(.horizontal, 4)

            if totalDeferred > 0 {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Estimated Cost")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(String(format: "$%.0f", totalDeferred))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.healthRed)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Items")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("\(deferredItems.count)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                    }
                }
                .padding(16)
                .background(Color.healthRed.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            if deferredItems.isEmpty {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.healthGreen)
                    Text("No deferred maintenance. You're all caught up!")
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                ForEach(deferredItems) { item in
                    HStack(spacing: 12) {
                        AssetIconView(type: item.assetType, size: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.taskTitle)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("\(item.assetName) · \(item.daysOverdue) days overdue")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let cost = item.estimatedCost {
                            Text(String(format: "$%.0f", cost))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.healthRed)
                        }
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
    }

    @ViewBuilder
    private var tcoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cost of Ownership")
                .font(.headline)
                .padding(.horizontal, 4)

            if totalCost > 0 {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Spent")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(String(format: "$%.0f", totalCost))
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            ForEach(tcoItems) { item in
                HStack(spacing: 12) {
                    AssetIconView(type: item.assetType, size: 36)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.assetName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text("\(item.recordCount) service\(item.recordCount == 1 ? "" : "s") logged")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(String(format: "$%.0f", item.totalCost))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        if item.avgCostPerService > 0 {
                            Text(String(format: "~$%.0f/service", item.avgCostPerService))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(14)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private func recompute() {
        let vm = RunwayViewModel(modelContext: modelContext)
        deferredItems = vm.computeDeferredMaintenance()
        tcoItems = vm.computeTCO()
        totalDeferred = vm.totalDeferredCost()
        totalCost = vm.totalCostAllAssets()
    }
}
