import SwiftUI
import SwiftData

struct AssetDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let asset: Asset

    @State private var showCreateTask = false
    @State private var showLogService = false
    @State private var showShareSheet = false
    @State private var pdfData: Data?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                if !asset.children.isEmpty {
                    section(title: "Systems") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(asset.children) { child in
                                    subAssetChip(child)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.horizontal, -16)
                    }
                }

                section(title: "Open Tasks") {
                    if asset.openTasks.isEmpty {
                        HStack {
                            Image(systemName: "leaf.fill")
                                .foregroundStyle(Color.healthGreen)
                            Text("Nothing due. Nice.")
                                .foregroundStyle(.secondary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    } else {
                        VStack(spacing: 10) {
                            ForEach(asset.openTasks) { task in
                                taskRow(task)
                            }
                        }
                    }
                }

                section(title: "Documents") {
                    NavigationLink {
                        DocumentVaultView(asset: asset)
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.forAssetType(asset.type).opacity(0.2))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "doc.text.fill")
                                    .foregroundStyle(Color.forAssetType(asset.type))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Document Vault")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text(asset.documents.isEmpty ? "No documents" : "\(asset.documents.count) document\(asset.documents.count == 1 ? "" : "s")")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(14)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                section(title: "Service History") {
                    if asset.serviceRecords.isEmpty {
                        Text("No services logged yet.")
                            .foregroundStyle(.secondary)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    } else {
                        VStack(spacing: 10) {
                            ForEach(asset.serviceRecords.sorted(by: { $0.date > $1.date })) { record in
                                serviceRow(record)
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    WarmthButton(title: "Add Task", systemImage: "plus", action: { showCreateTask = true })
                    WarmthButton(title: "Log Service", systemImage: "wrench.and.screwdriver", style: .bordered, action: { showLogService = true })
                }
                .padding(.top, 8)

                Button {
                    pdfData = PDFExportService.generatePassport(for: asset)
                    showShareSheet = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.richtext")
                        Text("Export Passport")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        .navigationTitle(asset.name)
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showCreateTask) {
            CreateTaskView(preselectedAsset: asset)
        }
        .sheet(isPresented: $showLogService) {
            CreateTaskView(preselectedAsset: asset, backdated: true)
        }
        .sheet(isPresented: $showShareSheet) {
            if let data = pdfData {
                ShareSheet(items: [data])
            }
        }
    }

    @ViewBuilder
    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let data = asset.heroPhotoData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.forAssetType(asset.type).opacity(0.6),
                                    Color.forAssetType(asset.type).opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: asset.type.systemImage)
                        .font(.system(size: 80, weight: .regular))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .frame(height: 200)
            }

            HStack(spacing: 10) {
                AssetIconView(type: asset.type, size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    if let year = asset.year, let make = asset.make, let model = asset.model {
                        Text(verbatim: "\(year) \(make) \(model)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else if let address = asset.address {
                        Text(address)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(asset.type.displayName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if let mileage = asset.currentMileage {
                        Text(verbatim: "\(Int(mileage).formatted(.number.grouping(.automatic))) \(asset.type.trackingUnit)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()

                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.forHealth(asset.healthStatus))
                        .frame(width: 10, height: 10)
                    Text(healthText)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(Color.forHealth(asset.healthStatus))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.forHealth(asset.healthStatus).opacity(0.12), in: Capsule())
            }
        }
    }

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .padding(.horizontal, 4)
            content()
        }
    }

    @ViewBuilder
    private func subAssetChip(_ child: Asset) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Color.forAssetType(child.type).opacity(0.2))
                    .frame(width: 52, height: 52)
                Image(systemName: iconForSystem(name: child.name))
                    .font(.title3)
                    .foregroundStyle(Color.forAssetType(child.type))
            }
            Text(child.name)
                .font(.caption)
                .lineLimit(1)
        }
        .frame(width: 74)
    }

    private func iconForSystem(name: String) -> String {
        let n = name.lowercased()
        if n.contains("hvac") { return "wind" }
        if n.contains("water") { return "drop.fill" }
        if n.contains("roof") { return "house.lodge.fill" }
        if n.contains("electric") { return "bolt.fill" }
        return "gearshape.fill"
    }

    @ViewBuilder
    private func taskRow(_ task: ServiceTask) -> some View {
        HStack(spacing: 12) {
            Image(systemName: task.isOverdue ? "exclamationmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(task.isOverdue ? Color.healthRed : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack(spacing: 4) {
                    Text(task.eta.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let assignee = task.assignee {
                        Text("·").foregroundStyle(.secondary)
                        Text(assignee.name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
            Button {
                let vm = TaskViewModel(modelContext: modelContext)
                vm.complete(task, by: task.assignee)
                HapticService.taskCompleted()
            } label: {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.healthGreen)
            }
            .accessibilityLabel("Complete task")
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @ViewBuilder
    private func serviceRow(_ record: ServiceRecord) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "wrench.and.screwdriver.fill")
                .font(.title3)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(record.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack(spacing: 6) {
                    Text(record.date.monthDay)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let cost = record.cost {
                        Text("·").foregroundStyle(.secondary)
                        Text(String(format: "$%.2f", cost))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let performer = record.performedBy {
                        Text("·").foregroundStyle(.secondary)
                        Text(performer.name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var healthText: String {
        switch asset.healthStatus {
        case .green: return "Healthy"
        case .yellow: return "Attention"
        case .red: return "Overdue"
        }
    }
}
