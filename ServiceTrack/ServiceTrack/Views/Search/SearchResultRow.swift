import SwiftUI

enum SearchResultRow {
    @ViewBuilder
    static func asset(_ asset: Asset) -> some View {
        HStack(spacing: 12) {
            AssetIconView(type: asset.type, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(asset.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    Text(asset.type.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let make = asset.make, let model = asset.model {
                        Text("·").foregroundStyle(.secondary)
                        Text("\(make) \(model)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            Spacer()
            Circle()
                .fill(Color.forHealth(asset.healthStatus))
                .frame(width: 8, height: 8)
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    @ViewBuilder
    static func task(_ task: ServiceTask) -> some View {
        HStack(spacing: 12) {
            Image(systemName: task.status == .completed ? "checkmark.circle.fill" : task.isOverdue ? "exclamationmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(task.status == .completed ? Color.healthGreen : task.isOverdue ? Color.healthRed : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    if let assetName = task.asset?.name {
                        Text(assetName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text("·").foregroundStyle(.secondary)
                    Text(task.eta.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    @ViewBuilder
    static func event(_ event: HouseholdEvent) -> some View {
        HStack(spacing: 12) {
            if let typeRaw = event.assetTypeRaw, let type = AssetType(rawValue: typeRaw) {
                AssetIconView(type: type, size: 32)
            } else {
                Image(systemName: "bell.fill")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title)
                    .font(.subheadline)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    Text(event.timestamp.monthDay)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let member = event.member {
                        Text("·").foregroundStyle(.secondary)
                        Text(member.name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
