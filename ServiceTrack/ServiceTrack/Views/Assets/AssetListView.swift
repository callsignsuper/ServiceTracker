import SwiftUI
import SwiftData

struct AssetListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Asset.createdAt, order: .reverse) private var assets: [Asset]
    @Query private var households: [Household]

    @State private var showAddAsset = false
    @State private var showSearch = false

    // Only show top-level assets (not sub-assets)
    private var topLevelAssets: [Asset] {
        assets.filter { $0.parent == nil }
    }

    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if topLevelAssets.isEmpty {
                    EmptyStateView(
                        systemImage: "square.grid.2x2.fill",
                        title: "No assets yet",
                        message: "Add your first car, motorcycle, boat, or home to start tracking maintenance.",
                        actionTitle: "Add Asset",
                        action: { showAddAsset = true }
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(topLevelAssets) { asset in
                                NavigationLink(value: asset) {
                                    AssetCardView(asset: asset)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(16)
                    }
                    .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
                }
            }
            .navigationTitle("Assets")
            .navigationDestination(for: Asset.self) { asset in
                AssetDetailView(asset: asset)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showSearch = true
                        } label: {
                            Image(systemName: "magnifyingglass")
                        }
                        .accessibilityLabel("Search")

                        Button {
                            showAddAsset = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                        }
                        .accessibilityLabel("Add asset")
                    }
                }
            }
            .fullScreenCover(isPresented: $showSearch) {
                GlobalSearchView()
            }
            .sheet(isPresented: $showAddAsset) {
                AddAssetView()
            }
        }
    }
}

/// A single asset card for the grid.
struct AssetCardView: View {
    let asset: Asset

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                if let data = asset.heroPhotoData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 100)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.forAssetType(asset.type).opacity(0.5),
                                        Color.forAssetType(asset.type).opacity(0.25)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: asset.type.systemImage)
                            .font(.system(size: 44, weight: .medium))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .frame(height: 100)
                }

                // Health dot
                Circle()
                    .fill(Color.forHealth(asset.healthStatus))
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(.white, lineWidth: 2))
                    .padding(8)
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(asset.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Image(systemName: asset.type.systemImage)
                        .font(.caption2)
                        .foregroundStyle(Color.forAssetType(asset.type))
                    Text(asset.type.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .padding(8)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(asset.name), \(asset.type.displayName), health \(healthLabel(asset.healthStatus))")
    }

    private func healthLabel(_ s: HealthStatus) -> String {
        switch s {
        case .green: return "good"
        case .yellow: return "attention needed"
        case .red: return "overdue"
        }
    }
}
